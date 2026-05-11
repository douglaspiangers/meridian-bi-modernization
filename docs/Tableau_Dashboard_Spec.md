# Tableau Dashboard Requirements
## Meridian Capital Group | BI Modernization

**Version:** 1.0  
**Status:** Approved for development  
**Data source:** SQL Server — connect to `vw_*` views only, not raw tables  
**Audience:** BI developer responsible for Tableau implementation

---

## Data Connection

All dashboards connect to the same SQL Server data source. Use live connection or a daily scheduled extract — do not connect to raw tables directly. The certified views (`vw_kpi_monthly_dashboard`, `vw_dim_client_enriched`, `vw_advisor_performance`, `vw_fact_transactions_enriched`) already contain all necessary joins, calculated columns, and business logic. Recalculating anything in Tableau that the views already provide should be avoided.

---

## Page 1 — Executive Overview

**Who uses it:** CFO, COO, Head of Finance. Opened at the start of every leadership meeting.

**What it needs to show:**
- Monthly revenue (inbound transactions only — the SQL view already filters this correctly)
- Month-over-month change, with clear positive/negative visual treatment
- Active client count for the selected period
- Closed Won revenue and number of deals for the month
- Weighted pipeline value (open opportunities × probability)
- Revenue trend over the last 12–36 months as a line chart
- Revenue breakdown by region

**Filters:** Month/date range selector, region. Default view should open on the last 12 months.

**Data source:** `vw_kpi_monthly_dashboard`

**Notes:** The revenue figure on this page must match exactly what Finance sees when they run the SQL query in `03_kpi_validation.sql`. This is the whole point of the migration — one number, one source.

---

## Page 2 — Client Portfolio

**Who uses it:** Head of Retail Banking, Head of Private Banking, relationship managers.

**What it needs to show:**
- Client count by segment (Retail, Private, Corporate) and region
- Age distribution of the client base
- Engagement status breakdown — how many clients are active, cooling, at risk, or inactive. The `vw_dim_client_enriched` view already computes this based on days since last transaction.
- A client-level table showing the top accounts by revenue, with their engagement status and assigned advisor visible

**Filters:** Segment, region, status, advisor.

**Data source:** `vw_dim_client_enriched`

**Notes:** "At Risk" clients (no transaction in 180+ days) are the main output this page should make actionable — advisors should be able to filter to their own book and see who needs contact.

---

## Page 3 — Sales Pipeline

**Who uses it:** Head of Sales, regional team leads, Sales Ops.

**What it needs to show:**
- Pipeline by stage — count and total value at each stage (Prospecting through Closed Won)
- Win rate by department and by region
- Weighted pipeline value by region (amount × probability)
- Advisor leaderboard: won revenue, win rate, and target attainment for each advisor. Target attainment should be color-coded — green above target, yellow between 70–100%, red below 70%.

**Filters:** Region, department, advisor, date range (created date), stage.

**Data source:** `fact_sales_pipeline` joined to `dim_advisors`, `dim_clients`, `dim_products` — or use `vw_advisor_performance` for the leaderboard section.

**Notes:** This page replaces the manual consolidation process that currently takes Sales Ops several hours per week. The weighted pipeline calculation is already in the views — do not recalculate in Tableau.

---

## Page 4 — Product Performance

**Who uses it:** Head of Finance, product managers, senior advisors.

**What it needs to show:**
- Revenue by product category (Loan, Insurance, Investment, Card, Deposit)
- Margin percentage per product, sorted from highest to lowest
- A scatter showing revenue vs. estimated gross margin per product — this is the view Finance has never had and was one of the identified gaps
- Product revenue trend over time (monthly, by category)

**Filters:** Category, year, region.

**Data source:** `dim_products` joined to `fact_sales_pipeline`

**Notes:** The margin figures come from `dim_products.margin_pct`. Insurance and Card products carry significantly higher margins than Deposit products — this comparison should be immediately visible on the page.

---

## Page 5 — BI Health Scorecard

**Who uses it:** BI team, Finance leadership. Used during the transition period and for ongoing monitoring.

**What it needs to show:**
- The historical revenue gap: a chart showing, month by month, how far Finance, Sales, and Management diverged from the SQL baseline during 2022–2024. This is the "before" picture.
- Data quality indicators: completeness rates, referential integrity status, last refresh timestamp
- Gap resolution status: a simple tracker showing which of the six identified gaps have been resolved

**Data source:** `excel_kpi_reports` joined to `vw_kpi_monthly_dashboard` for the historical comparison; static parameters for gap resolution status (updated by the BA team as each gap closes).

**Notes:** Once all gaps are resolved and the migration is complete, this page can be retired or repurposed as a data ops monitor.

---

## Visual Standards

| Element | Specification |
|---|---|
| Primary color | `#1f4e79` (dark blue) |
| Positive trend | `#1a7a4a` (green) |
| Negative trend | `#c0392b` (red) |
| Warning / neutral | `#e6a817` (amber) |
| Background | White or very light gray |
| "Data as of" label | Visible on every page, bottom right |

These are guidelines, not hard requirements. The developer should apply judgment on what looks clean in Tableau — the priority is readability, not matching a specific pixel spec.
