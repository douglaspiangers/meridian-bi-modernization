# AS-IS Assessment — Meridian Capital Group BI Environment

**Assessment Date:** Q4 2024
**Scope:** Enterprise reporting, KPI management, data infrastructure
**Conducted by:** BI Transformation Team

---

## 1. Executive Summary

The current BI environment at Meridian Capital Group relies on manually maintained Excel workbooks distributed across three departments. Over a 36-month review period, the same KPIs were reported with diverging values by Finance, Sales, and Management — with no mechanism to identify which version was correct. The absence of a shared data layer and a certified KPI dictionary is the primary source of analytical risk.

---

## 2. Current Tool Landscape

| Layer | Tool | Owner | Refresh Frequency |
|---|---|---|---|
| Data storage | Shared network drives + local files | IT / individual teams | Ad hoc |
| Reporting | Excel (manual workbooks) | Finance, Sales, Management | Weekly |
| Distribution | Email attachments | Each team independently | Monday morning |
| Visualization | Excel charts | Finance | Monthly |
| Data integration | Manual copy-paste across workbooks | Finance analyst | Weekly |

---

## 3. Data Assets Inventoried

| Dataset | Format | Owner | Rows (approx.) | Last Updated |
|---|---|---|---|---|
| Client master | Excel (.xlsx) | Finance | ~2,000 | Weekly |
| Account ledger | Excel (.xlsx) | Finance | ~4,500 | Daily |
| Transaction history | CSV export from core banking | IT | ~80,000 / year | Monthly |
| Sales pipeline | Excel (.xlsx) | Sales team | ~3,000 open | Daily |
| Advisor roster | Excel (.xlsx) | HR | ~50 | Quarterly |
| KPI summary reports | Excel (.xlsx) | Finance, Sales, Mgmt | 36 monthly | Monthly |

---

## 4. Key Pain Points Documented

### 4.1 Revenue Definition Inconsistency — CRITICAL

Three teams reported "Total Revenue" for the same period using different methodologies:

| Team | Methodology | Structural Problem |
|---|---|---|
| Finance | Sum of all transaction volume | Counts debit outflows as revenue — inflates by ~40-60% |
| Sales | Closed Won opportunity value | Excludes transaction-level inflows (interest, fees) |
| Management | Closed Won + 70% weighted pipeline | Mixes actual and projected figures without clear labeling |

No team's number matched the SQL-validated baseline. Finance consistently overstated due to double-counting debit transactions.

### 4.2 Active Client Count Divergence — HIGH

Finance used a static client count from the last quarterly HR snapshot. The SQL-validated count tracked active clients based on transaction activity, producing a 5-15% variance month over month.

### 4.3 No Centralized Pipeline View — HIGH

The sales pipeline was maintained in individual advisor spreadsheets, consolidated manually by the Sales Ops team. No single file covered all five regions simultaneously.

### 4.4 Advisor Performance Not Tracked Cross-Functionally — MEDIUM

Management had no real-time view of individual advisor win rates, revenue attainment, or open pipeline by region. This data existed in four separate Excel files owned by department heads.

### 4.5 Product Margin Invisible — MEDIUM

Finance tracked revenue by transaction type, not by product. Margin per product was stored in a separate HR/Finance spreadsheet and never joined to the revenue report.

### 4.6 Reporting Lag — LOW (Operational Risk)

The Monday morning report cycle meant decisions made Thursday-Friday used data that was 5-7 days old. During month-end close, lag reached 10 days.

---

## 5. Process Diagram (AS-IS)

```
Core Banking System
       │
       │ Monthly CSV export (manual)
       ▼
  IT Shared Drive
       │
       ├──► Finance Analyst ──► Excel KPI Report ──► Email to Management
       │         │
       │         └──► Copy-paste adjustments ──► Version_FINAL_v3.xlsx
       │
       ├──► Sales Team ──► Separate pipeline Excel ──► Email to Management
       │
       └──► HR ──► Advisor roster ──► Quarterly update only

  Management
       │
       └──► Manually reconciles 3 emails, picks one number
```

---

## 6. Risk Summary

| Risk | Likelihood | Impact | Current Mitigation |
|---|---|---|---|
| Wrong KPI cited in board meeting | High | Critical | None |
| Stale client count drives wrong staffing | Medium | High | None |
| Pipeline mis-forecast due to spreadsheet error | High | High | Manual cross-check (ad hoc) |
| Data loss from local file storage | Medium | Critical | Network drive backup (weekly) |

---

## 7. Stakeholder Inputs

> *"We've had three board meetings where Finance and Sales presented different revenue numbers. The CFO stopped trusting either report."*
> — Head of Finance

> *"I update my pipeline spreadsheet daily, but by the time Management sees it, it's already outdated."*
> — Senior Sales Advisor, Northeast Region

> *"I don't have visibility into which advisors are above target until the quarterly review."*
> — Chief Operating Officer
