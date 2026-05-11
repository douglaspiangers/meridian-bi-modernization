# Tableau Dashboard Specification
## Meridian Capital Group — BI Modernization

**Version:** 1.0
**Target Platform:** Tableau Server (on-premise) or Tableau Cloud
**Data Source:** SQL Server — connect to certified views (`vw_*`) only

---

## Connection Setup

| Setting | Value |
|---|---|
| Data source type | SQL Server (Live or Extract) |
| Server | `meridian-dw.internal` |
| Database | `MeridianDW` |
| Authentication | Windows AD (Service Account) |
| Tables to use | `vw_*` views only — never raw tables |
| Extract schedule | Daily at 06:00 AM |

---

## Dashboard 1 — Executive Overview

**Purpose:** Single screen for CFO and C-suite. Revenue KPIs, client health, pipeline snapshot.

### Layout (1280 × 800)

```
┌──────────────────────────────────────────────────────────────────────┐
│  MERIDIAN CAPITAL GROUP │ Executive Overview          [Month filter] │
├───────────┬───────────┬───────────┬───────────┬──────────────────────┤
│ Revenue   │ Active    │ Closed Won│ Weighted  │  YTD vs Target       │
│ $X.XM     │ Clients   │ $X.XM     │ Pipeline  │  [Bullet chart]      │
│ ▲ X% MoM  │ X,XXX     │ X deals   │ $X.XM     │                      │
├───────────┴───────────┴───────────┴───────────┤                      │
│  Monthly Revenue Trend (line, 36M)             │                      │
│  [SQL Baseline line, dark blue #1f4e79]        ├──────────────────────┤
│                                                │  Client Status       │
│                                                │  [Donut chart]       │
├────────────────────────────────────────────────┤  Active / Cooling /  │
│  Revenue by Region (horizontal bar, 5 regions) │  At Risk / Inactive  │
└────────────────────────────────────────────────┴──────────────────────┘
```

### KPI Cards
| Metric | Source View | Calculation | Format |
|---|---|---|---|
| Monthly Revenue | `vw_kpi_monthly_dashboard` | `SUM(total_revenue)` filtered to selected month | `$#,##0.0K` |
| MoM Change | `vw_kpi_monthly_dashboard` | `revenue_mom_pct` | `+0.0%;-0.0%` with conditional color |
| Active Clients | `vw_kpi_monthly_dashboard` | `MAX(active_clients)` | `#,##0` |
| Closed Won | `vw_kpi_monthly_dashboard` | `SUM(closed_won_revenue)` | `$#,##0.0K` |
| Weighted Pipeline | `vw_kpi_monthly_dashboard` | `SUM(weighted_pipeline)` | `$#,##0.0K` |

### Filters
- Date range (month selector, default: last 12 months)
- Region (multi-select)

### Colors
- Primary: `#1f4e79` (dark blue)
- Positive delta: `#1a7a4a`
- Negative delta: `#c0392b`
- Background: `#f8f9fa`

---

## Dashboard 2 — Client Portfolio

**Purpose:** Client segmentation, engagement health, churn risk identification.

### Layout

```
┌──────────────────────────────────────────────────────────────┐
│  Client Portfolio                  [Segment] [Region] [Status]│
├───────────────────────┬──────────────────────────────────────┤
│ Segment breakdown     │ Age distribution (histogram, 10-yr bins)│
│ [Stacked bar by region│ Retail vs Private vs Corporate overlay│
│  Retail/Private/Corp] │                                        │
├───────────────────────┴──────────────────────────────────────┤
│ Engagement Status Map                                         │
│ [Treemap: size=client_count, color=engagement_status]        │
│  Engaged (green) / Cooling (yellow) / At Risk (orange) /     │
│  Inactive (red)                                               │
├──────────────────────────────────────────────────────────────┤
│ Top 20 clients by revenue (table: name, segment, revenue,    │
│  last transaction, engagement status, advisor)                │
└──────────────────────────────────────────────────────────────┘
```

### Key Calculated Fields

```
// Days since last transaction
DATEDIFF('day', [Last Transaction Date], TODAY())

// Engagement status
IF [Status] != 'Active' THEN 'Inactive'
ELSEIF DATEDIFF('day', [Last Transaction Date], TODAY()) > 180 THEN 'At Risk'
ELSEIF DATEDIFF('day', [Last Transaction Date], TODAY()) > 90  THEN 'Cooling'
ELSE 'Engaged'
END

// Engagement color
IF [Engagement Status] = 'Engaged'  THEN '#1a7a4a'
ELSEIF [Engagement Status] = 'Cooling' THEN '#e6a817'
ELSEIF [Engagement Status] = 'At Risk'  THEN '#e07b39'
ELSE '#c0392b'
END
```

### Source View
`vw_dim_client_enriched` — all fields available, including `engagement_status`, `total_revenue`, `days_since_last_txn`

---

## Dashboard 3 — Sales Pipeline

**Purpose:** Real-time pipeline funnel, win rates, advisor leaderboard.

### Layout

```
┌──────────────────────────────────────────────────────────────────┐
│  Sales Pipeline                   [Region] [Department] [Quarter] │
├──────────────────────────┬───────────────────────────────────────┤
│ Pipeline Funnel           │ Win Rate by Department                │
│ [Horizontal funnel chart] │ [Bar chart: Retail / Private /        │
│  Prospecting → Closed Won │  Investment / Insurance]              │
├──────────────────────────┴───────────────────────────────────────┤
│ Weighted Pipeline by Region and Stage                             │
│ [Stacked bar: region on x-axis, stage color segments]             │
├──────────────────────────────────────────────────────────────────┤
│ Advisor Leaderboard (top 10)                                      │
│ [Table: Rank | Name | Dept | Won Revenue | Win Rate | vs Target] │
│  Target attainment shown as color bar (green ≥100%, red <70%)   │
└──────────────────────────────────────────────────────────────────┘
```

### Key Calculated Fields

```
// Weighted pipeline value
SUM([Amount] * [Probability] / 100)

// Win rate
SUM(IF [Stage] = 'Closed Won' THEN 1 ELSE 0 END)
/ COUNT([Opportunity Id])

// Target attainment color
IF [Target Attainment Pct] >= 100 THEN '#1a7a4a'
ELSEIF [Target Attainment Pct] >= 70 THEN '#e6a817'
ELSE '#c0392b'
END
```

### Source Views
- `vw_advisor_performance` — advisor scorecard
- `fact_sales_pipeline JOIN dim_clients JOIN dim_products` — pipeline detail

---

## Dashboard 4 — Product Performance

**Purpose:** Revenue and margin by product category, cross-sell opportunity identification.

### Layout

```
┌──────────────────────────────────────────────────────────────┐
│  Product Performance               [Category] [Year] [Region] │
├──────────────────────┬───────────────────────────────────────┤
│ Revenue by Category  │ Margin % by Product (sorted bar)       │
│ [Donut chart]        │ [Horizontal bar, color by category]    │
│ Loan/Insurance/      │                                        │
│ Investment/Card/     │                                        │
│ Deposit              │                                        │
├──────────────────────┴───────────────────────────────────────┤
│ Top Products — Revenue vs. Gross Margin Scatter               │
│ [X = won_revenue, Y = estimated_gross_margin, size = deals,  │
│  color = category, label = product_name for top 10]          │
├──────────────────────────────────────────────────────────────┤
│ Product mix trend (12 months, stacked area by category)       │
└──────────────────────────────────────────────────────────────┘
```

### Key Calculated Fields

```
// Estimated gross margin
SUM([Won Revenue]) * AVG([Margin Pct]) / 100

// Revenue share by category
SUM([Won Revenue]) / TOTAL(SUM([Won Revenue]))
```

### Source View
`fact_sales_pipeline JOIN dim_products` — all margin and product detail

---

## Dashboard 5 — BI Health Scorecard

**Purpose:** Tracks ongoing data quality and reporting consistency post-migration. Demonstrates the improvement achieved over the Excel baseline.

### Layout

```
┌──────────────────────────────────────────────────────────────────┐
│  BI Health Scorecard                              [As of: {date}] │
├───────────┬──────────────┬──────────────┬───────────────────────┤
│ Data      │ Report       │ KPI          │  Revenue Accuracy      │
│ Quality   │ Freshness    │ Consistency  │  SQL vs Excel delta    │
│ Score     │ (hours since │ Score        │  [Line chart: 36M]     │
│ XX/100    │  last refresh│ XX/100       │                        │
├───────────┴──────────────┴──────────────┤                        │
│ Discrepancy History (Excel era)          │                        │
│ [Bar chart: monthly delta $ by team]     ├────────────────────────┤
│ Finance / Sales / Management vs SQL      │ Gap Resolution Status  │
│                                          │ [Progress bars: 6 gaps]│
│                                          │ GAP-01 ████████ 100%   │
│                                          │ GAP-02 ████████ 100%   │
│                                          │ ...                    │
└──────────────────────────────────────────┴────────────────────────┘
```

### Source
- `excel_kpi_reports JOIN vw_kpi_monthly_dashboard` — for delta chart
- Static parameter for gap resolution status (updated by BA team)

---

## Global Design Standards

| Element | Specification |
|---|---|
| Font | Tableau Book (body), Tableau Bold (KPI values) |
| Primary color | `#1f4e79` |
| Secondary color | `#2e86ab` |
| Positive/negative | `#1a7a4a` / `#c0392b` |
| Warning | `#e6a817` |
| Background | `#f8f9fa` (light) or `#ffffff` |
| Grid lines | Light gray `#dee2e6`, 1px |
| KPI card size | 180 × 100 px |
| Padding (all containers) | 12 px |
| Title font size | 14 pt Bold |
| Axis label size | 10 pt Regular |
| Tooltip | All charts: show dimension, measure, % of total |
