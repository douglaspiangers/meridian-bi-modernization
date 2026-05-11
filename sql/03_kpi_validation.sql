-- =============================================================================
-- Meridian Capital Group — KPI Validation
-- Compares the three revenue methodologies used across departments against
-- the SQL-calculated baseline. Quantifies the monthly divergence.
-- =============================================================================

USE MeridianDW;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- SECTION 1 — Baseline: SQL-calculated monthly revenue
-- Revenue = inflow transactions (Credit + Interest + Fee income)
-- ─────────────────────────────────────────────────────────────────────────────
WITH sql_revenue AS (
    SELECT
        FORMAT(date, 'yyyy-MM')                 AS report_month,
        SUM(CASE WHEN transaction_type IN ('Credit','Interest','Fee')
                 THEN amount ELSE 0 END)         AS sql_true_revenue,
        COUNT(*)                                 AS total_transactions,
        COUNT(DISTINCT account_id)               AS active_accounts,
        AVG(amount)                              AS avg_transaction_value
    FROM fact_transactions
    GROUP BY FORMAT(date, 'yyyy-MM')
)
SELECT *
FROM sql_revenue
ORDER BY report_month;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- SECTION 2 — Finance method: all transaction volume (double-counts debits)
-- ─────────────────────────────────────────────────────────────────────────────
SELECT
    FORMAT(date, 'yyyy-MM')  AS report_month,
    SUM(amount)              AS finance_reported_revenue,
    COUNT(*)                 AS transaction_count
FROM fact_transactions
GROUP BY FORMAT(date, 'yyyy-MM')
ORDER BY report_month;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- SECTION 3 — Sales method: Closed Won opportunities in the month
-- ─────────────────────────────────────────────────────────────────────────────
SELECT
    FORMAT(created_date, 'yyyy-MM')  AS report_month,
    SUM(CASE WHEN stage = 'Closed Won' THEN amount ELSE 0 END)  AS sales_reported_revenue,
    COUNT(CASE WHEN stage = 'Closed Won' THEN 1 END)            AS closed_won_count
FROM fact_sales_pipeline
GROUP BY FORMAT(created_date, 'yyyy-MM')
ORDER BY report_month;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- SECTION 4 — Management method: Closed Won + 70% weighted open pipeline
-- ─────────────────────────────────────────────────────────────────────────────
SELECT
    FORMAT(created_date, 'yyyy-MM')  AS report_month,
    SUM(CASE WHEN stage = 'Closed Won'
             THEN amount
             WHEN stage NOT IN ('Closed Won','Closed Lost')
             THEN amount * probability / 100.0 * 0.70
             ELSE 0 END)             AS mgmt_reported_revenue
FROM fact_sales_pipeline
GROUP BY FORMAT(created_date, 'yyyy-MM')
ORDER BY report_month;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- SECTION 5 — Side-by-side comparison: all four methods per month
-- ─────────────────────────────────────────────────────────────────────────────
WITH sql_rev AS (
    SELECT
        FORMAT(date, 'yyyy-MM') AS report_month,
        SUM(CASE WHEN transaction_type IN ('Credit','Interest','Fee') THEN amount ELSE 0 END) AS sql_revenue
    FROM fact_transactions
    GROUP BY FORMAT(date, 'yyyy-MM')
),
finance_rev AS (
    SELECT FORMAT(date, 'yyyy-MM') AS report_month, SUM(amount) AS finance_revenue
    FROM fact_transactions
    GROUP BY FORMAT(date, 'yyyy-MM')
),
sales_rev AS (
    SELECT
        FORMAT(created_date, 'yyyy-MM') AS report_month,
        SUM(CASE WHEN stage = 'Closed Won' THEN amount ELSE 0 END) AS sales_revenue
    FROM fact_sales_pipeline
    GROUP BY FORMAT(created_date, 'yyyy-MM')
),
mgmt_rev AS (
    SELECT
        FORMAT(created_date, 'yyyy-MM') AS report_month,
        SUM(CASE WHEN stage = 'Closed Won' THEN amount
                 WHEN stage NOT IN ('Closed Won','Closed Lost') THEN amount * probability / 100.0 * 0.70
                 ELSE 0 END) AS mgmt_revenue
    FROM fact_sales_pipeline
    GROUP BY FORMAT(created_date, 'yyyy-MM')
)
SELECT
    s.report_month,
    ROUND(s.sql_revenue,     2) AS sql_baseline,
    ROUND(f.finance_revenue, 2) AS finance_method,
    ROUND(sr.sales_revenue,  2) AS sales_method,
    ROUND(m.mgmt_revenue,    2) AS management_method,
    ROUND(f.finance_revenue - s.sql_revenue, 2) AS finance_vs_sql_delta,
    ROUND(sr.sales_revenue  - s.sql_revenue, 2) AS sales_vs_sql_delta,
    ROUND(m.mgmt_revenue    - s.sql_revenue, 2) AS mgmt_vs_sql_delta,
    ROUND((f.finance_revenue - s.sql_revenue) / NULLIF(s.sql_revenue, 0) * 100, 1) AS finance_pct_error,
    ROUND((sr.sales_revenue  - s.sql_revenue) / NULLIF(s.sql_revenue, 0) * 100, 1) AS sales_pct_error,
    ROUND((m.mgmt_revenue    - s.sql_revenue) / NULLIF(s.sql_revenue, 0) * 100, 1) AS mgmt_pct_error
FROM sql_rev s
LEFT JOIN finance_rev f  ON s.report_month = f.report_month
LEFT JOIN sales_rev   sr ON s.report_month = sr.report_month
LEFT JOIN mgmt_rev    m  ON s.report_month = m.report_month
ORDER BY s.report_month;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- SECTION 6 — Annual summary: total discrepancy per year
-- ─────────────────────────────────────────────────────────────────────────────
WITH sql_rev AS (
    SELECT
        YEAR(date) AS yr,
        SUM(CASE WHEN transaction_type IN ('Credit','Interest','Fee') THEN amount ELSE 0 END) AS sql_revenue
    FROM fact_transactions
    GROUP BY YEAR(date)
),
finance_rev AS (
    SELECT YEAR(date) AS yr, SUM(amount) AS finance_revenue
    FROM fact_transactions
    GROUP BY YEAR(date)
)
SELECT
    s.yr                                              AS year,
    ROUND(s.sql_revenue,     0)                       AS sql_baseline,
    ROUND(f.finance_revenue, 0)                       AS finance_method,
    ROUND(f.finance_revenue - s.sql_revenue, 0)       AS absolute_delta,
    ROUND((f.finance_revenue - s.sql_revenue)
          / s.sql_revenue * 100, 1)                   AS pct_overstatement
FROM sql_rev s
JOIN finance_rev f ON s.yr = f.yr
ORDER BY s.yr;
GO
