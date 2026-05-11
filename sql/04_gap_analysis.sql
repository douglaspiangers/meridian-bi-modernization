-- =============================================================================
-- Meridian Capital Group — BI Gap Analysis
-- Documents the delta between legacy Excel reporting and validated SQL metrics.
-- Each section maps to a specific gap identified during the BI assessment.
-- =============================================================================

USE MeridianDW;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- GAP 01 — Revenue Definition Inconsistency
-- Root cause: no shared KPI dictionary; each team counts differently
-- ─────────────────────────────────────────────────────────────────────────────
WITH sql_monthly AS (
    SELECT
        FORMAT(date, 'yyyy-MM') AS report_month,
        SUM(CASE WHEN transaction_type IN ('Credit','Interest','Fee') THEN amount ELSE 0 END) AS sql_revenue
    FROM fact_transactions
    GROUP BY FORMAT(date, 'yyyy-MM')
),
excel_monthly AS (
    SELECT report_month, reporting_team, total_revenue_reported
    FROM excel_kpi_reports
)
SELECT
    e.report_month,
    e.reporting_team,
    ROUND(e.total_revenue_reported, 2)                                          AS excel_reported,
    ROUND(s.sql_revenue,            2)                                          AS sql_validated,
    ROUND(e.total_revenue_reported - s.sql_revenue, 2)                          AS delta,
    ROUND((e.total_revenue_reported - s.sql_revenue)
          / NULLIF(s.sql_revenue, 0) * 100, 1)                                  AS pct_variance,
    CASE
        WHEN ABS((e.total_revenue_reported - s.sql_revenue)
                 / NULLIF(s.sql_revenue, 0)) > 0.20 THEN 'Critical'
        WHEN ABS((e.total_revenue_reported - s.sql_revenue)
                 / NULLIF(s.sql_revenue, 0)) > 0.10 THEN 'High'
        WHEN ABS((e.total_revenue_reported - s.sql_revenue)
                 / NULLIF(s.sql_revenue, 0)) > 0.05 THEN 'Medium'
        ELSE 'Low'
    END AS risk_level
FROM excel_monthly e
JOIN sql_monthly   s ON e.report_month = s.report_month
ORDER BY e.report_month, e.reporting_team;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- GAP 02 — Active Client Count discrepancy
-- Excel reports used a static snapshot; SQL reflects real-time account status
-- ─────────────────────────────────────────────────────────────────────────────
WITH sql_active AS (
    SELECT
        FORMAT(t.date, 'yyyy-MM') AS report_month,
        COUNT(DISTINCT a.client_id) AS sql_active_clients
    FROM fact_transactions t
    JOIN dim_accounts a ON t.account_id = a.account_id
    JOIN dim_clients  c ON a.client_id  = c.client_id
    WHERE c.status = 'Active'
    GROUP BY FORMAT(t.date, 'yyyy-MM')
),
excel_active AS (
    SELECT report_month, reporting_team, active_clients_reported
    FROM excel_kpi_reports
    WHERE reporting_team = 'Finance'
)
SELECT
    e.report_month,
    e.active_clients_reported                               AS excel_count,
    s.sql_active_clients                                    AS sql_count,
    e.active_clients_reported - s.sql_active_clients        AS delta,
    ROUND(CAST(e.active_clients_reported - s.sql_active_clients AS FLOAT)
          / NULLIF(s.sql_active_clients, 0) * 100, 1)       AS pct_variance
FROM excel_active e
JOIN sql_active   s ON e.report_month = s.report_month
ORDER BY e.report_month;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- GAP 03 — Pipeline coverage: what Excel missed vs. what SQL can see
-- ─────────────────────────────────────────────────────────────────────────────
SELECT
    region,
    stage,
    COUNT(*)                                               AS opportunity_count,
    ROUND(SUM(amount), 0)                                  AS total_amount,
    ROUND(AVG(CAST(probability AS FLOAT)), 1)              AS avg_probability,
    ROUND(SUM(amount * probability / 100.0), 0)            AS weighted_pipeline
FROM fact_sales_pipeline
WHERE stage NOT IN ('Closed Won','Closed Lost')
GROUP BY region, stage
ORDER BY region, weighted_pipeline DESC;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- GAP 04 — Advisor performance: not tracked in Excel at all
-- ─────────────────────────────────────────────────────────────────────────────
SELECT
    a.advisor_id,
    a.first_name + ' ' + a.last_name                       AS advisor_name,
    a.department,
    a.region,
    a.revenue_target,
    COUNT(p.opportunity_id)                                AS total_opportunities,
    SUM(CASE WHEN p.stage = 'Closed Won' THEN p.amount ELSE 0 END) AS closed_revenue,
    ROUND(
        SUM(CASE WHEN p.stage = 'Closed Won' THEN p.amount ELSE 0 END)
        / NULLIF(a.revenue_target, 0) * 100, 1)            AS target_attainment_pct,
    ROUND(
        CAST(SUM(CASE WHEN p.stage = 'Closed Won' THEN 1 ELSE 0 END) AS FLOAT)
        / NULLIF(COUNT(p.opportunity_id), 0) * 100, 1)     AS win_rate_pct
FROM dim_advisors a
LEFT JOIN fact_sales_pipeline p ON a.advisor_id = p.assigned_advisor
GROUP BY a.advisor_id, a.first_name, a.last_name, a.department, a.region, a.revenue_target
ORDER BY closed_revenue DESC;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- GAP 05 — Product margin visibility: Excel had product names, not margin
-- ─────────────────────────────────────────────────────────────────────────────
SELECT
    pr.category,
    pr.product_name,
    pr.margin_pct,
    COUNT(p.opportunity_id)                                AS pipeline_deals,
    SUM(CASE WHEN p.stage = 'Closed Won' THEN p.amount ELSE 0 END) AS won_revenue,
    ROUND(
        SUM(CASE WHEN p.stage = 'Closed Won' THEN p.amount ELSE 0 END)
        * pr.margin_pct / 100, 0)                          AS estimated_gross_margin,
    ROUND(AVG(CAST(p.probability AS FLOAT)), 1)            AS avg_win_probability
FROM dim_products pr
LEFT JOIN fact_sales_pipeline p ON pr.product_id = p.product_id
GROUP BY pr.product_id, pr.category, pr.product_name, pr.margin_pct
ORDER BY estimated_gross_margin DESC;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- GAP 06 — Reporting lag analysis
-- Measures how far each Excel report's "active client" count drifts over time
-- (proxy for reporting freshness before automation)
-- ─────────────────────────────────────────────────────────────────────────────
WITH ranked AS (
    SELECT
        report_month,
        reporting_team,
        active_clients_reported,
        AVG(active_clients_reported) OVER (
            ORDER BY report_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS rolling_3m_avg,
        ROW_NUMBER() OVER (PARTITION BY reporting_team ORDER BY report_month) AS rn
    FROM excel_kpi_reports
)
SELECT
    report_month,
    reporting_team,
    active_clients_reported,
    ROUND(rolling_3m_avg, 0)                               AS rolling_3m_avg,
    active_clients_reported - ROUND(rolling_3m_avg, 0)     AS deviation_from_trend
FROM ranked
ORDER BY report_month, reporting_team;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- GAP SUMMARY — Consolidated gap registry for executive presentation
-- ─────────────────────────────────────────────────────────────────────────────
SELECT
    gap_id,
    gap_name,
    impacted_teams,
    root_cause,
    risk_level,
    fix_in_tableau,
    estimated_effort_days
FROM (VALUES
    (1, 'Revenue definition mismatch',   'Finance, Sales, Management',
     'No shared KPI dictionary',                   'Critical', 'Certified KPI layer in SQL view', 5),
    (2, 'Active client count divergence','Finance, Management',
     'Static Excel snapshot vs. live data',        'High',     'Live dim_clients filter in Tableau', 2),
    (3, 'Pipeline not tracked centrally','Sales, Management',
     'Pipeline data stored in individual spreadsheets', 'High', 'fact_sales_pipeline → Tableau pipeline page', 4),
    (4, 'Advisor performance invisible', 'Management',
     'No cross-team view of advisor results',      'Medium',   'Advisor Performance Tableau page', 3),
    (5, 'Product margin not reported',   'Finance',
     'Excel lacked product master data join',      'Medium',   'dim_products join in Tableau', 1),
    (6, 'Reporting freshness unknown',   'All teams',
     '3-5 day manual refresh cycle',               'Low',      'Scheduled Tableau extract refresh', 1)
) AS t(gap_id, gap_name, impacted_teams, root_cause, risk_level, fix_in_tableau, estimated_effort_days)
ORDER BY gap_id;
GO
