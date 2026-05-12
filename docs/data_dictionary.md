# Data Dictionary — Meridian Capital Group
**Source systems reviewed during BI assessment | Q4 2024**

This document describes the tables and fields identified across the company's data sources during the assessment. The data originates from three systems: the core banking platform (transaction and account records), the CRM (client and sales pipeline), and HR (advisor roster). All three currently export to the IT shared drive as CSV files on separate schedules.

Relationships between tables are described at the end of each section.

---

## clients

Client master table. One row per client. Maintained by Finance and updated weekly from the CRM export.

| Column | Type | Description |
|---|---|---|
| client_id | VARCHAR | Unique client identifier (e.g. CL00142) |
| first_name | VARCHAR | Client first name |
| last_name | VARCHAR | Client last name |
| age | INTEGER | Client age at time of last record update |
| segment | VARCHAR | Business segment: `Retail`, `Private`, or `Corporate` |
| region | VARCHAR | Geographic region: Northeast, Southeast, Midwest, Southwest, West |
| account_open_date | DATE | Date the first account was opened |
| status | VARCHAR | Current client status: `Active`, `Inactive`, or `Dormant` |
| advisor_id | VARCHAR | FK → advisors.advisor_id. The relationship manager assigned to this client |

**Notes from assessment:** The `status` field reflects the last CRM export and is not updated between exports. Clients who closed accounts mid-month may remain listed as Active until the next weekly pull. This is the root cause of the active client count divergence identified in GAP-02.

---

## accounts

One row per account. A single client can hold multiple accounts of different types.

| Column | Type | Description |
|---|---|---|
| account_id | VARCHAR | Unique account identifier (e.g. AC001847) |
| client_id | VARCHAR | FK → clients.client_id |
| account_type | VARCHAR | `Checking`, `Savings`, `Investment`, or `Insurance` |
| balance | DECIMAL | Current balance at time of last extract |
| open_date | DATE | Date the account was opened |
| status | VARCHAR | `Active` or `Closed` |

**Notes from assessment:** Balance reflects a point-in-time snapshot from the monthly IT export — it does not update between extracts. Some closed accounts still carry a residual balance due to pending fee processing.

---

## transactions

Transaction history exported from the core banking system. One row per transaction. This is the most granular and reliable dataset in the environment — it comes directly from the banking platform with no manual handling.

| Column | Type | Description |
|---|---|---|
| transaction_id | VARCHAR | Unique transaction identifier |
| account_id | VARCHAR | FK → accounts.account_id |
| date | DATE | Transaction date |
| transaction_type | VARCHAR | `Credit`, `Debit`, `Fee`, `Interest`, or `Transfer` |
| amount | DECIMAL | Transaction value in USD. Always positive — direction is indicated by transaction_type |
| category | VARCHAR | Business category (e.g. Salary Deposit, Rent, Monthly Fee, Savings Interest) |
| channel | VARCHAR | `Online`, `Mobile`, `Branch`, or `ATM` |

**Notes from assessment:** This is the only table that arrives as a raw system export with no manual edits. All KPI discrepancies identified in GAP-01 trace back to how teams were aggregating this table — not to data quality problems in the table itself. Revenue should be calculated as `SUM(amount)` filtered to `transaction_type IN ('Credit', 'Interest', 'Fee')` only.

---

## products

Product catalog maintained by Finance. One row per product offering.

| Column | Type | Description |
|---|---|---|
| product_id | VARCHAR | Unique product identifier (e.g. PR012) |
| product_name | VARCHAR | Product name (e.g. Personal Loan, Visa Platinum, Term Life Insurance) |
| category | VARCHAR | `Loan`, `Insurance`, `Investment`, `Card`, or `Deposit` |
| margin_pct | DECIMAL | Gross margin percentage for this product |
| active | BOOLEAN | Whether the product is currently offered |

**Notes from assessment:** This table exists in a separate Finance spreadsheet and has never been joined to transaction or pipeline data in any existing report. Margin percentages range from 0.4% (Checking Account) to 11.5% (Whole Life Insurance) — a spread that has never been visible to leadership. This gap is documented in GAP-05.

---

## sales_pipeline

Opportunity pipeline. One row per sales opportunity. Currently maintained in individual advisor spreadsheets and consolidated manually by Sales Ops every week.

| Column | Type | Description |
|---|---|---|
| opportunity_id | VARCHAR | Unique opportunity identifier (e.g. OPP00234) |
| client_id | VARCHAR | FK → clients.client_id |
| product_id | VARCHAR | FK → products.product_id |
| stage | VARCHAR | Current stage: `Prospecting`, `Qualification`, `Proposal`, `Negotiation`, `Closed Won`, `Closed Lost` |
| amount | DECIMAL | Estimated deal value in USD |
| probability | INTEGER | Advisor's estimated win probability (0–100) |
| assigned_advisor | VARCHAR | FK → advisors.advisor_id |
| created_date | DATE | Date the opportunity was created |
| closed_date | DATE | Date the opportunity was closed. Null for open opportunities |
| region | VARCHAR | Region where the opportunity was sourced |

**Notes from assessment:** Because this data lives in multiple spreadsheets, `closed_date` is frequently missing even for lost deals — advisors don't always update the file after a deal closes. The manual weekly consolidation introduces additional inconsistencies. This is the core issue in GAP-03.

---

## advisors

Advisor roster maintained by HR. Updated quarterly.

| Column | Type | Description |
|---|---|---|
| advisor_id | VARCHAR | Unique advisor identifier (e.g. ADV017) |
| first_name | VARCHAR | Advisor first name |
| last_name | VARCHAR | Advisor last name |
| department | VARCHAR | `Retail Banking`, `Private Banking`, `Investment Advisory`, or `Insurance` |
| region | VARCHAR | Region the advisor is based in |
| hire_date | DATE | Date of hire |
| revenue_target | DECIMAL | Annual revenue target in USD |

**Notes from assessment:** Quarterly refresh frequency means advisor departures and new hires are often not reflected for weeks. Revenue targets are set annually and stored only in this file — they have never been joined to actual closed revenue for comparison.

---

## excel_kpi_reports

Monthly KPI summary reports as submitted by each team for 36 consecutive months (January 2022 – December 2024). One row per team per month. This table captures the legacy reporting as-is, including the diverging revenue figures that were the starting point of the assessment.

| Column | Type | Description |
|---|---|---|
| report_month | CHAR(7) | Reporting period in YYYY-MM format |
| reporting_team | VARCHAR | `Finance`, `Sales`, or `Management` |
| total_revenue_reported | DECIMAL | Revenue figure as reported by that team for that month |
| active_clients_reported | INTEGER | Active client count as reported |
| new_accounts_reported | INTEGER | New accounts opened, as reported |
| avg_transaction_value | DECIMAL | Average transaction value for the month |
| methodology_note | VARCHAR | Brief description of how the team calculated revenue that month |

**Notes from assessment:** The `total_revenue_reported` column across teams is the primary evidence for GAP-01. Running the same period against `transactions` with the correct filter produces a different number than all three teams — Finance is consistently the furthest off.

---

## Table Relationships

```
clients ──────────── accounts ──────── transactions
   │                                        
   │──── sales_pipeline ──── products       
   │                                        
   └──── advisors (via advisor_id)           
```

- `accounts.client_id` → `clients.client_id`
- `transactions.account_id` → `accounts.account_id`
- `sales_pipeline.client_id` → `clients.client_id`
- `sales_pipeline.product_id` → `products.product_id`
- `sales_pipeline.assigned_advisor` → `advisors.advisor_id`
- `clients.advisor_id` → `advisors.advisor_id`
