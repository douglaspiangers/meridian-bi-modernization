-- =============================================================================
-- Meridian Capital Group — Data Warehouse Schema
-- SQL Server T-SQL
-- =============================================================================

USE MeridianDW;
GO

-- ── Advisors
CREATE TABLE dim_advisors (
    advisor_id      VARCHAR(10)   NOT NULL PRIMARY KEY,
    first_name      VARCHAR(50)   NOT NULL,
    last_name       VARCHAR(50)   NOT NULL,
    department      VARCHAR(50)   NOT NULL,
    region          VARCHAR(30)   NOT NULL,
    hire_date       DATE          NOT NULL,
    revenue_target  DECIMAL(15,2) NOT NULL,
    CONSTRAINT chk_adv_dept CHECK (department IN (
        'Retail Banking','Private Banking','Investment Advisory','Insurance'
    ))
);
GO

-- ── Products
CREATE TABLE dim_products (
    product_id    VARCHAR(10)   NOT NULL PRIMARY KEY,
    product_name  VARCHAR(100)  NOT NULL,
    category      VARCHAR(30)   NOT NULL,
    margin_pct    DECIMAL(5,2)  NOT NULL,
    active        BIT           NOT NULL DEFAULT 1,
    CONSTRAINT chk_prod_cat CHECK (category IN (
        'Loan','Insurance','Investment','Card','Deposit'
    ))
);
GO

-- ── Clients
CREATE TABLE dim_clients (
    client_id         VARCHAR(10)  NOT NULL PRIMARY KEY,
    first_name        VARCHAR(50)  NOT NULL,
    last_name         VARCHAR(50)  NOT NULL,
    age               TINYINT      NOT NULL,
    segment           VARCHAR(20)  NOT NULL,
    region            VARCHAR(30)  NOT NULL,
    account_open_date DATE         NOT NULL,
    status            VARCHAR(20)  NOT NULL DEFAULT 'Active',
    advisor_id        VARCHAR(10)  NULL,
    CONSTRAINT fk_cli_adv  FOREIGN KEY (advisor_id) REFERENCES dim_advisors(advisor_id),
    CONSTRAINT chk_cli_seg CHECK (segment IN ('Retail','Private','Corporate')),
    CONSTRAINT chk_cli_sta CHECK (status  IN ('Active','Inactive','Dormant'))
);
GO

-- ── Accounts
CREATE TABLE dim_accounts (
    account_id    VARCHAR(10)   NOT NULL PRIMARY KEY,
    client_id     VARCHAR(10)   NOT NULL,
    account_type  VARCHAR(20)   NOT NULL,
    balance       DECIMAL(15,2) NOT NULL DEFAULT 0,
    open_date     DATE          NOT NULL,
    status        VARCHAR(10)   NOT NULL DEFAULT 'Active',
    CONSTRAINT fk_acc_cli  FOREIGN KEY (client_id)  REFERENCES dim_clients(client_id),
    CONSTRAINT chk_acc_typ CHECK (account_type IN ('Checking','Savings','Investment','Insurance')),
    CONSTRAINT chk_acc_sta CHECK (status        IN ('Active','Closed'))
);
GO

-- ── Transactions (fact)
CREATE TABLE fact_transactions (
    transaction_id    VARCHAR(15)   NOT NULL PRIMARY KEY,
    account_id        VARCHAR(10)   NOT NULL,
    date              DATE          NOT NULL,
    transaction_type  VARCHAR(15)   NOT NULL,
    amount            DECIMAL(15,2) NOT NULL,
    category          VARCHAR(50)   NULL,
    channel           VARCHAR(20)   NOT NULL,
    CONSTRAINT fk_txn_acc  FOREIGN KEY (account_id) REFERENCES dim_accounts(account_id),
    CONSTRAINT chk_txn_typ CHECK (transaction_type IN ('Credit','Debit','Fee','Interest','Transfer')),
    CONSTRAINT chk_txn_amt CHECK (amount > 0)
);
GO

-- ── Sales Pipeline (fact)
CREATE TABLE fact_sales_pipeline (
    opportunity_id    VARCHAR(10)   NOT NULL PRIMARY KEY,
    client_id         VARCHAR(10)   NOT NULL,
    product_id        VARCHAR(10)   NOT NULL,
    stage             VARCHAR(20)   NOT NULL,
    amount            DECIMAL(15,2) NOT NULL,
    probability       TINYINT       NOT NULL,
    assigned_advisor  VARCHAR(10)   NOT NULL,
    created_date      DATE          NOT NULL,
    closed_date       DATE          NULL,
    region            VARCHAR(30)   NOT NULL,
    CONSTRAINT fk_pipe_cli  FOREIGN KEY (client_id)        REFERENCES dim_clients(client_id),
    CONSTRAINT fk_pipe_prod FOREIGN KEY (product_id)       REFERENCES dim_products(product_id),
    CONSTRAINT fk_pipe_adv  FOREIGN KEY (assigned_advisor) REFERENCES dim_advisors(advisor_id),
    CONSTRAINT chk_pipe_stg CHECK (stage IN (
        'Prospecting','Qualification','Proposal','Negotiation','Closed Won','Closed Lost'
    )),
    CONSTRAINT chk_pipe_prob CHECK (probability BETWEEN 0 AND 100)
);
GO

-- ── Excel KPI Legacy Reports
CREATE TABLE excel_kpi_reports (
    report_id                INT          NOT NULL IDENTITY(1,1) PRIMARY KEY,
    report_month             CHAR(7)      NOT NULL,
    reporting_team           VARCHAR(20)  NOT NULL,
    total_revenue_reported   DECIMAL(18,2) NOT NULL,
    active_clients_reported  INT          NOT NULL,
    new_accounts_reported    INT          NOT NULL,
    avg_transaction_value    DECIMAL(10,2) NULL,
    methodology_note         VARCHAR(200) NULL,
    CONSTRAINT chk_kpi_team CHECK (reporting_team IN ('Finance','Sales','Management'))
);
GO

-- ── Indexes for query performance
CREATE NONCLUSTERED INDEX ix_txn_date        ON fact_transactions  (date);
CREATE NONCLUSTERED INDEX ix_txn_account     ON fact_transactions  (account_id);
CREATE NONCLUSTERED INDEX ix_txn_type        ON fact_transactions  (transaction_type);
CREATE NONCLUSTERED INDEX ix_pipe_stage      ON fact_sales_pipeline(stage);
CREATE NONCLUSTERED INDEX ix_pipe_advisor    ON fact_sales_pipeline(assigned_advisor);
CREATE NONCLUSTERED INDEX ix_pipe_created    ON fact_sales_pipeline(created_date);
CREATE NONCLUSTERED INDEX ix_acc_client      ON dim_accounts       (client_id);
CREATE NONCLUSTERED INDEX ix_cli_segment     ON dim_clients        (segment);
CREATE NONCLUSTERED INDEX ix_cli_region      ON dim_clients        (region);
GO
