-- =============================================================================
-- Meridian Capital Group — Data Quality Assessment
-- Runs a full profile of each table: nulls, duplicates, referential integrity,
-- value distribution, and date range validation.
-- =============================================================================

USE MeridianDW;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- SECTION 1 — Row counts per table
-- ─────────────────────────────────────────────────────────────────────────────
SELECT
    'dim_advisors'       AS table_name, COUNT(*) AS row_count FROM dim_advisors
UNION ALL SELECT 'dim_products',        COUNT(*) FROM dim_products
UNION ALL SELECT 'dim_clients',         COUNT(*) FROM dim_clients
UNION ALL SELECT 'dim_accounts',        COUNT(*) FROM dim_accounts
UNION ALL SELECT 'fact_transactions',   COUNT(*) FROM fact_transactions
UNION ALL SELECT 'fact_sales_pipeline', COUNT(*) FROM fact_sales_pipeline
UNION ALL SELECT 'excel_kpi_reports',   COUNT(*) FROM excel_kpi_reports;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- SECTION 2 — Duplicate primary keys
-- ─────────────────────────────────────────────────────────────────────────────
SELECT 'dim_clients — duplicate client_id' AS check_name,
       COUNT(*) - COUNT(DISTINCT client_id) AS duplicates
FROM dim_clients
UNION ALL
SELECT 'dim_accounts — duplicate account_id',
       COUNT(*) - COUNT(DISTINCT account_id)
FROM dim_accounts
UNION ALL
SELECT 'fact_transactions — duplicate transaction_id',
       COUNT(*) - COUNT(DISTINCT transaction_id)
FROM fact_transactions
UNION ALL
SELECT 'fact_sales_pipeline — duplicate opportunity_id',
       COUNT(*) - COUNT(DISTINCT opportunity_id)
FROM fact_sales_pipeline;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- SECTION 3 — Referential integrity violations
-- ─────────────────────────────────────────────────────────────────────────────
SELECT 'Accounts without valid client' AS check_name, COUNT(*) AS violations
FROM dim_accounts a
LEFT JOIN dim_clients c ON a.client_id = c.client_id
WHERE c.client_id IS NULL
UNION ALL
SELECT 'Transactions without valid account', COUNT(*)
FROM fact_transactions t
LEFT JOIN dim_accounts a ON t.account_id = a.account_id
WHERE a.account_id IS NULL
UNION ALL
SELECT 'Pipeline entries without valid client', COUNT(*)
FROM fact_sales_pipeline p
LEFT JOIN dim_clients c ON p.client_id = c.client_id
WHERE c.client_id IS NULL
UNION ALL
SELECT 'Pipeline entries without valid product', COUNT(*)
FROM fact_sales_pipeline p
LEFT JOIN dim_products pr ON p.product_id = pr.product_id
WHERE pr.product_id IS NULL
UNION ALL
SELECT 'Pipeline entries without valid advisor', COUNT(*)
FROM fact_sales_pipeline p
LEFT JOIN dim_advisors a ON p.assigned_advisor = a.advisor_id
WHERE a.advisor_id IS NULL;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- SECTION 4 — NULL rates per key column
-- ─────────────────────────────────────────────────────────────────────────────
SELECT
    'fact_transactions' AS table_name,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN transaction_type IS NULL THEN 1 ELSE 0 END) AS null_type,
    SUM(CASE WHEN amount           IS NULL THEN 1 ELSE 0 END) AS null_amount,
    SUM(CASE WHEN channel          IS NULL THEN 1 ELSE 0 END) AS null_channel,
    SUM(CASE WHEN category         IS NULL THEN 1 ELSE 0 END) AS null_category
FROM fact_transactions;

SELECT
    'dim_clients' AS table_name,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN age       IS NULL THEN 1 ELSE 0 END) AS null_age,
    SUM(CASE WHEN segment   IS NULL THEN 1 ELSE 0 END) AS null_segment,
    SUM(CASE WHEN region    IS NULL THEN 1 ELSE 0 END) AS null_region,
    SUM(CASE WHEN status    IS NULL THEN 1 ELSE 0 END) AS null_status,
    SUM(CASE WHEN advisor_id IS NULL THEN 1 ELSE 0 END) AS null_advisor
FROM dim_clients;

SELECT
    'fact_sales_pipeline' AS table_name,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN closed_date IS NULL AND stage IN ('Closed Won','Closed Lost') THEN 1 ELSE 0 END)
        AS missing_closed_date,
    SUM(CASE WHEN amount = 0 THEN 1 ELSE 0 END) AS zero_amount,
    SUM(CASE WHEN probability NOT BETWEEN 0 AND 100 THEN 1 ELSE 0 END) AS invalid_probability
FROM fact_sales_pipeline;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- SECTION 5 — Date range validation (expected: 2022-01-01 to 2024-12-31)
-- ─────────────────────────────────────────────────────────────────────────────
SELECT
    MIN(date) AS earliest_transaction,
    MAX(date) AS latest_transaction,
    COUNT(DISTINCT YEAR(date)) AS distinct_years,
    COUNT(DISTINCT FORMAT(date,'yyyy-MM')) AS distinct_months
FROM fact_transactions;

SELECT
    MIN(created_date) AS earliest_opportunity,
    MAX(created_date) AS latest_opportunity,
    MIN(closed_date)  AS earliest_close,
    MAX(closed_date)  AS latest_close
FROM fact_sales_pipeline;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- SECTION 6 — Distribution checks
-- ─────────────────────────────────────────────────────────────────────────────
-- Transaction type split
SELECT
    transaction_type,
    COUNT(*)                                                AS txn_count,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,1)) AS pct
FROM fact_transactions
GROUP BY transaction_type
ORDER BY txn_count DESC;

-- Client segment split
SELECT
    segment,
    COUNT(*)                                                AS client_count,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,1)) AS pct
FROM dim_clients
GROUP BY segment
ORDER BY client_count DESC;

-- Account status
SELECT
    status,
    COUNT(*) AS account_count
FROM dim_accounts
GROUP BY status;

-- Pipeline stage distribution
SELECT
    stage,
    COUNT(*) AS opportunity_count,
    SUM(amount) AS total_amount,
    AVG(amount) AS avg_amount
FROM fact_sales_pipeline
GROUP BY stage
ORDER BY opportunity_count DESC;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- SECTION 7 — Outlier detection in transaction amounts
-- ─────────────────────────────────────────────────────────────────────────────
WITH stats AS (
    SELECT
        transaction_type,
        AVG(amount)                        AS mean_amount,
        STDEV(amount)                      AS std_amount,
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY amount) OVER (PARTITION BY transaction_type) AS q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY amount) OVER (PARTITION BY transaction_type) AS q3
    FROM fact_transactions
    GROUP BY transaction_type, amount
)
SELECT DISTINCT
    transaction_type,
    ROUND(MIN(mean_amount) OVER (PARTITION BY transaction_type), 2) AS mean_amount,
    ROUND(MIN(std_amount)  OVER (PARTITION BY transaction_type), 2) AS std_amount,
    ROUND(MIN(q1)          OVER (PARTITION BY transaction_type), 2) AS q1,
    ROUND(MIN(q3)          OVER (PARTITION BY transaction_type), 2) AS q3,
    ROUND(MIN(q3 - q1)     OVER (PARTITION BY transaction_type), 2) AS iqr
FROM stats
ORDER BY transaction_type;
GO

-- ─────────────────────────────────────────────────────────────────────────────
-- SECTION 8 — Data quality scorecard summary
-- ─────────────────────────────────────────────────────────────────────────────
WITH ref_violations AS (
    SELECT COUNT(*) AS v FROM fact_transactions t
    LEFT JOIN dim_accounts a ON t.account_id = a.account_id
    WHERE a.account_id IS NULL
),
total_txn AS (SELECT COUNT(*) AS n FROM fact_transactions),
null_cat  AS (SELECT COUNT(*) AS n FROM fact_transactions WHERE category IS NULL),
closed_missing AS (
    SELECT COUNT(*) AS n FROM fact_sales_pipeline
    WHERE stage IN ('Closed Won','Closed Lost') AND closed_date IS NULL
),
total_pipe AS (SELECT COUNT(*) AS n FROM fact_sales_pipeline)
SELECT
    'Referential integrity (transactions)'  AS dimension,
    CASE WHEN v.v = 0 THEN 'PASS' ELSE 'FAIL' END AS status,
    v.v AS issues_found
FROM ref_violations v
UNION ALL
SELECT
    'Transaction NULL category rate',
    CASE WHEN CAST(n.n AS FLOAT) / t.n < 0.05 THEN 'PASS' ELSE 'WARN' END,
    n.n
FROM null_cat n, total_txn t
UNION ALL
SELECT
    'Pipeline closed_date completeness',
    CASE WHEN c.n = 0 THEN 'PASS' ELSE 'FAIL' END,
    c.n
FROM closed_missing c
CROSS JOIN total_pipe;
GO
