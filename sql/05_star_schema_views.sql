-- =============================================================================
-- Meridian Capital Group — Proposed Views for Tableau Integration
--
-- These views are the recommended data layer to be created on top of the
-- existing source tables as part of the migration. The goal is to centralize
-- business logic (revenue definition, engagement status, KPI calculations)
-- in SQL so that Tableau pulls certified numbers without recalculating anything.
--
-- To be reviewed and approved by the DBA team before deployment.
-- =============================================================================

USE MeridianDW;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- dim_date — Calendar dimension (2022-2024, pre-expanded)
-- ─────────────────────────────────────────────────────────────────────────────
CREATE OR ALTER VIEW vw_dim_date AS
WITH dates AS (
    SELECT CAST('2022-01-01' AS DATE) AS full_date
    UNION ALL
    SELECT DATEADD(DAY, 1, full_date)
    FROM dates
    WHERE full_date < '2024-12-31'
)
SELECT
    full_date,
    YEAR(full_date)                             AS year,
    MONTH(full_date)                            AS month_num,
    DATENAME(MONTH, full_date)                  AS month_name,
    FORMAT(full_date, 'yyyy-MM')                AS year_month,
    DATEPART(QUARTER, full_date)                AS quarter,
    'Q' + CAST(DATEPART(QUARTER, full_date) AS VARCHAR)
        + ' ' + CAST(YEAR(full_date) AS VARCHAR) AS quarter_label,
    DATEPART(WEEKDAY, full_date)                AS weekday_num,
    DATENAME(WEEKDAY, full_date)                AS weekday_name,
    CASE WHEN DATEPART(WEEKDAY, full_date) IN (1,7) THEN 1 ELSE 0 END AS is_weekend,
    EOMONTH(full_date)                          AS last_day_of_month
FROM dates
OPTION (MAXRECURSION 1500);
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- vw_dim_client_enriched — Client with lifetime value and risk flags
-- ─────────────────────────────────────────────────────────────────────────────
CREATE OR ALTER VIEW vw_dim_client_enriched AS
WITH client_txn AS (
    SELECT
        a.client_id,
        COUNT(t.transaction_id)                                          AS total_transactions,
        SUM(t.amount)                                                    AS total_volume,
        SUM(CASE WHEN t.transaction_type IN ('Credit','Interest','Fee')
                 THEN t.amount ELSE 0 END)                               AS total_revenue,
        MAX(t.date)                                                      AS last_transaction_date,
        MIN(t.date)                                                      AS first_transaction_date,
        COUNT(DISTINCT a.account_id)                                     AS account_count
    FROM fact_transactions t
    JOIN dim_accounts a ON t.account_id = a.account_id
    GROUP BY a.client_id
),
pipeline_summary AS (
    SELECT
        client_id,
        SUM(CASE WHEN stage = 'Closed Won' THEN amount ELSE 0 END)      AS won_revenue,
        COUNT(CASE WHEN stage NOT IN ('Closed Won','Closed Lost') THEN 1 END) AS open_opportunities
    FROM fact_sales_pipeline
    GROUP BY client_id
)
SELECT
    c.client_id,
    c.first_name + ' ' + c.last_name   AS full_name,
    c.age,
    c.segment,
    c.region,
    c.status,
    c.account_open_date,
    c.advisor_id,
    a.first_name + ' ' + a.last_name   AS advisor_name,
    a.department                        AS advisor_department,
    COALESCE(ct.total_transactions, 0) AS total_transactions,
    COALESCE(ct.total_revenue, 0)      AS total_revenue,
    COALESCE(ct.account_count, 0)      AS account_count,
    ct.last_transaction_date,
    DATEDIFF(DAY, ct.last_transaction_date, '2024-12-31') AS days_since_last_txn,
    COALESCE(ps.won_revenue, 0)        AS pipeline_won_revenue,
    COALESCE(ps.open_opportunities, 0) AS open_opportunities,
    CASE
        WHEN c.status != 'Active'                                           THEN 'Inactive'
        WHEN DATEDIFF(DAY, ct.last_transaction_date, '2024-12-31') > 180   THEN 'At Risk'
        WHEN DATEDIFF(DAY, ct.last_transaction_date, '2024-12-31') > 90    THEN 'Cooling'
        ELSE 'Engaged'
    END AS engagement_status
FROM dim_clients c
LEFT JOIN dim_advisors      a  ON c.advisor_id = a.advisor_id
LEFT JOIN client_txn        ct ON c.client_id  = ct.client_id
LEFT JOIN pipeline_summary  ps ON c.client_id  = ps.client_id;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- vw_fact_transactions_enriched — Transactions with full context
-- ─────────────────────────────────────────────────────────────────────────────
CREATE OR ALTER VIEW vw_fact_transactions_enriched AS
SELECT
    t.transaction_id,
    t.date,
    YEAR(t.date)                        AS year,
    MONTH(t.date)                       AS month_num,
    FORMAT(t.date, 'yyyy-MM')           AS year_month,
    DATEPART(QUARTER, t.date)           AS quarter,
    t.transaction_type,
    t.amount,
    t.category,
    t.channel,
    a.account_id,
    a.account_type,
    a.balance                           AS current_balance,
    c.client_id,
    c.first_name + ' ' + c.last_name    AS client_name,
    c.segment,
    c.region,
    c.status                            AS client_status,
    adv.advisor_id,
    adv.first_name + ' ' + adv.last_name AS advisor_name,
    adv.department,
    CASE WHEN t.transaction_type IN ('Credit','Interest','Fee') THEN t.amount ELSE 0 END AS revenue_contribution,
    CASE WHEN t.transaction_type = 'Debit'    THEN t.amount ELSE 0 END AS debit_amount,
    CASE WHEN t.transaction_type = 'Transfer' THEN t.amount ELSE 0 END AS transfer_amount
FROM fact_transactions t
JOIN dim_accounts a   ON t.account_id  = a.account_id
JOIN dim_clients  c   ON a.client_id   = c.client_id
LEFT JOIN dim_advisors adv ON c.advisor_id = adv.advisor_id;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- vw_kpi_monthly_dashboard — Pre-aggregated monthly KPIs for Tableau
-- Single source of truth for the Executive Overview page
-- ─────────────────────────────────────────────────────────────────────────────
CREATE OR ALTER VIEW vw_kpi_monthly_dashboard AS
WITH monthly_txn AS (
    SELECT
        FORMAT(t.date, 'yyyy-MM')                                             AS year_month,
        SUM(CASE WHEN t.transaction_type IN ('Credit','Interest','Fee')
                 THEN t.amount ELSE 0 END)                                    AS total_revenue,
        SUM(t.amount)                                                         AS total_volume,
        COUNT(*)                                                              AS transaction_count,
        COUNT(DISTINCT t.account_id)                                          AS active_accounts,
        COUNT(DISTINCT a.client_id)                                           AS active_clients,
        AVG(t.amount)                                                         AS avg_transaction_value
    FROM fact_transactions t
    JOIN dim_accounts a ON t.account_id = a.account_id
    GROUP BY FORMAT(t.date, 'yyyy-MM')
),
monthly_pipeline AS (
    SELECT
        FORMAT(created_date, 'yyyy-MM')                                       AS year_month,
        SUM(CASE WHEN stage = 'Closed Won' THEN amount ELSE 0 END)            AS closed_won_revenue,
        COUNT(CASE WHEN stage = 'Closed Won' THEN 1 END)                      AS closed_won_count,
        SUM(CASE WHEN stage NOT IN ('Closed Won','Closed Lost')
                 THEN amount * probability / 100.0 ELSE 0 END)                AS weighted_pipeline
    FROM fact_sales_pipeline
    GROUP BY FORMAT(created_date, 'yyyy-MM')
)
SELECT
    t.year_month,
    LEFT(t.year_month, 4)                                                     AS year,
    ROUND(t.total_revenue,           2)                                       AS total_revenue,
    ROUND(t.total_volume,            2)                                       AS total_volume,
    t.transaction_count,
    t.active_accounts,
    t.active_clients,
    ROUND(t.avg_transaction_value,   2)                                       AS avg_transaction_value,
    COALESCE(ROUND(p.closed_won_revenue, 2), 0)                               AS closed_won_revenue,
    COALESCE(p.closed_won_count,    0)                                        AS closed_won_count,
    COALESCE(ROUND(p.weighted_pipeline, 2), 0)                                AS weighted_pipeline,
    ROUND(
        (t.total_revenue - LAG(t.total_revenue) OVER (ORDER BY t.year_month))
        / NULLIF(LAG(t.total_revenue) OVER (ORDER BY t.year_month), 0) * 100,
        1)                                                                    AS revenue_mom_pct
FROM monthly_txn t
LEFT JOIN monthly_pipeline p ON t.year_month = p.year_month;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- vw_advisor_performance — Advisor scorecard for Tableau leaderboard
-- ─────────────────────────────────────────────────────────────────────────────
CREATE OR ALTER VIEW vw_advisor_performance AS
SELECT
    a.advisor_id,
    a.first_name + ' ' + a.last_name                                          AS advisor_name,
    a.department,
    a.region,
    a.revenue_target,
    COUNT(p.opportunity_id)                                                   AS total_opportunities,
    COUNT(CASE WHEN p.stage = 'Closed Won'  THEN 1 END)                       AS won_count,
    COUNT(CASE WHEN p.stage = 'Closed Lost' THEN 1 END)                       AS lost_count,
    COUNT(CASE WHEN p.stage NOT IN ('Closed Won','Closed Lost') THEN 1 END)   AS open_count,
    ROUND(SUM(CASE WHEN p.stage = 'Closed Won'  THEN p.amount ELSE 0 END), 2) AS won_revenue,
    ROUND(SUM(CASE WHEN p.stage NOT IN ('Closed Won','Closed Lost')
                   THEN p.amount * p.probability / 100.0 ELSE 0 END), 2)     AS weighted_pipeline,
    ROUND(
        CAST(COUNT(CASE WHEN p.stage = 'Closed Won' THEN 1 END) AS FLOAT)
        / NULLIF(COUNT(p.opportunity_id), 0) * 100, 1)                       AS win_rate_pct,
    ROUND(
        SUM(CASE WHEN p.stage = 'Closed Won' THEN p.amount ELSE 0 END)
        / NULLIF(a.revenue_target, 0) * 100, 1)                              AS target_attainment_pct
FROM dim_advisors a
LEFT JOIN fact_sales_pipeline p ON a.advisor_id = p.assigned_advisor
GROUP BY a.advisor_id, a.first_name, a.last_name, a.department, a.region, a.revenue_target;
GO
