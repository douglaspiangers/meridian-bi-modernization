# Gap Analysis Report — BI Modernization
## Meridian Capital Group

**Report Date:** Q4 2024
**Prepared by:** BI Transformation Team
**Status:** Final

---

## 1. Purpose

This report documents the gaps between the current Excel-based reporting environment (AS-IS) and the target Tableau + SQL Server architecture (TO-BE). Each gap is classified by risk level, assigned a root cause, and mapped to a specific resolution in the target state.

---

## 2. Gap Registry

### GAP-01 — Revenue Definition Mismatch

| Attribute | Detail |
|---|---|
| **Risk Level** | Critical |
| **Impacted Teams** | Finance, Sales, Management |
| **Root Cause** | No shared KPI dictionary; each team defined revenue independently |
| **Quantified Impact** | Finance overstated revenue by 40-60% monthly due to double-counting debit transactions |
| **AS-IS** | Three Excel reports with three different revenue calculations, distributed by email |
| **TO-BE** | Single certified `vw_kpi_monthly_dashboard` SQL view consumed by all Tableau dashboards |
| **Fix** | Standardize revenue = `SUM(amount) WHERE transaction_type IN ('Credit','Interest','Fee')` |
| **Effort** | 5 days |

---

### GAP-02 — Active Client Count Divergence

| Attribute | Detail |
|---|---|
| **Risk Level** | High |
| **Impacted Teams** | Finance, Management |
| **Root Cause** | Excel used a static quarterly client snapshot instead of live account activity |
| **Quantified Impact** | 5-15% monthly variance between Excel count and SQL-validated count |
| **AS-IS** | Client count hardcoded in Finance Excel from last HR export |
| **TO-BE** | `vw_dim_client_enriched` view with real-time status filter in Tableau |
| **Fix** | Client count = `COUNT(DISTINCT client_id) WHERE status = 'Active'` from live data |
| **Effort** | 2 days |

---

### GAP-03 — Pipeline Not Tracked Centrally

| Attribute | Detail |
|---|---|
| **Risk Level** | High |
| **Impacted Teams** | Sales, Management |
| **Root Cause** | Pipeline data lived in individual advisor spreadsheets with no consolidation layer |
| **Quantified Impact** | ~3,000 open opportunities across 5 regions with no unified view; manual consolidation took 4+ hours/week |
| **AS-IS** | Multiple Excel files per region, merged manually by Sales Ops |
| **TO-BE** | `fact_sales_pipeline` table + Pipeline Tracker Tableau page |
| **Fix** | Centralized pipeline table with stage, region, probability, weighted value |
| **Effort** | 4 days |

---

### GAP-04 — Advisor Performance Not Visible Cross-Functionally

| Attribute | Detail |
|---|---|
| **Risk Level** | Medium |
| **Impacted Teams** | Management |
| **Root Cause** | Advisor results were stored in department-level Excel files; no cross-department aggregation |
| **Quantified Impact** | Performance reviews delayed by 3-5 days; no real-time target attainment tracking |
| **AS-IS** | Four separate Excel files, one per department, manually compiled for quarterly review |
| **TO-BE** | `vw_advisor_performance` view → Advisor Performance page in Tableau |
| **Fix** | Win rate, revenue attainment, and weighted pipeline per advisor in one view |
| **Effort** | 3 days |

---

### GAP-05 — Product Margin Not Reported

| Attribute | Detail |
|---|---|
| **Risk Level** | Medium |
| **Impacted Teams** | Finance |
| **Root Cause** | Product master data (with margin%) was never joined to transaction or pipeline data in Excel |
| **Quantified Impact** | Product mix decisions made without margin context; Insurance and Card categories carry 8-11% margin but were treated equally with low-margin Deposit products |
| **AS-IS** | Revenue reported by transaction type only; no product-level profitability |
| **TO-BE** | `dim_products JOIN fact_sales_pipeline` → Product Performance Tableau page |
| **Fix** | Join product master at pipeline and transaction level; surface margin per category |
| **Effort** | 1 day |

---

### GAP-06 — Reporting Freshness Not Tracked

| Attribute | Detail |
|---|---|
| **Risk Level** | Low (Operational) |
| **Impacted Teams** | All teams |
| **Root Cause** | Manual weekly refresh cycle with no timestamp or data freshness indicator |
| **Quantified Impact** | Decisions on Thursday used data from the prior Monday; 3-5 day lag standard, 10-day lag during month-end |
| **AS-IS** | No data freshness metadata in any Excel report |
| **TO-BE** | Tableau Server scheduled extract refresh (daily) with last-updated timestamp on every dashboard |
| **Fix** | Automated extract schedule + "Data as of: [date]" label on all Tableau views |
| **Effort** | 1 day |

---

## 3. Gap Summary Matrix

| Gap ID | Name | Risk | Effort (days) | Priority Score |
|---|---|---|---|---|
| GAP-01 | Revenue definition mismatch | Critical | 5 | 1 |
| GAP-02 | Active client count divergence | High | 2 | 2 |
| GAP-03 | Pipeline not tracked centrally | High | 4 | 3 |
| GAP-04 | Advisor performance not visible | Medium | 3 | 4 |
| GAP-05 | Product margin not reported | Medium | 1 | 5 |
| GAP-06 | Reporting freshness not tracked | Low | 1 | 6 |

**Total estimated remediation effort:** 16 days (3.5 weeks)

---

## 4. AS-IS vs. TO-BE Summary

| Dimension | AS-IS | TO-BE |
|---|---|---|
| Data platform | Shared drive + local Excel files | SQL Server Data Warehouse |
| KPI layer | None (each team defines own) | Certified SQL views (vw_kpi_*) |
| Reporting tool | Excel with manual refresh | Tableau Server with daily extract |
| Report distribution | Email attachments | Tableau published views (self-service) |
| Data freshness | 3-7 day lag | Daily refresh, timestamp visible |
| Advisor visibility | Quarterly manual review | Real-time Tableau scorecard |
| Revenue definition | 3 conflicting methods | Single SQL-certified baseline |
| Pipeline visibility | Regional Excel files | Centralized with weighted forecast |
