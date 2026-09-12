# Meridian Capital Group — BI Modernization

This project documents a BI environment assessment and modernization roadmap for a mid-market financial services company. The work covers the full analytical cycle: data profiling, KPI validation, gap analysis, SQL data modeling, and Tableau dashboard requirements.

---

## Background

Three departments — Finance, Sales, and Management — had been producing separate monthly revenue reports using different methodologies. The spread between the highest and lowest figure in a given month occasionally exceeded 60%, and leadership had lost confidence in the reporting function.

The assessment found that the underlying data was structurally sound. The problem was a missing shared definition of revenue and no central platform. The SQL validation showed Finance's method overstated revenue by approximately $38 million cumulatively over 36 months — not from bad data, but from including outgoing transactions in the revenue total.

---

## Project Structure

```
meridian-bi-modernization/
├── data/
│ └── raw/ ← source datasets (7 tables)
├── sql/
│ ├── 01_ddl_create_tables.sql
│ ├── 02_data_quality_checks.sql
│ ├── 03_kpi_validation.sql
│ ├── 04_gap_analysis.sql
│ └── 05_star_schema_views.sql
├── notebooks/
│ ├── 01_current_state_assessment.ipynb
│ ├── 02_data_quality_analysis.ipynb
│ ├── 03_kpi_gap_analysis.ipynb
│ ├── 04_migration_roadmap.ipynb
│ └── 05_executive_conclusion.ipynb
├── docs/
│ ├── AS_IS_Assessment.md
│ ├── Gap_Analysis_Report.md
│ ├── Tableau_Dashboard_Spec.md
│ └── Executive_Summary.md
├── generate_data.py
└── requirements.txt
```

---

## Datasets

| File | Rows | Description |
|---|---|---|
| `clients.csv` | 2,000 | Client master with segment, region, age, status, assigned advisor |
| `accounts.csv` | 4,500 | Account ledger: type, balance, open date, status |
| `transactions.csv` | 80,000 | Transaction history (2022–2024): type, amount, category, channel |
| `products.csv` | 30 | Product catalog with category and margin % |
| `sales_pipeline.csv` | 3,000 | Opportunity pipeline with stage, amount, probability, and advisor |
| `advisors.csv` | 50 | Advisor roster with department, region, and revenue target |
| `excel_kpi_reports.csv` | 108 | 36 months × 3 teams — the legacy Excel reports showing diverging KPIs |

```bash
python generate_data.py
```

---

## SQL (SQL Server T-SQL)

The scripts assume the source tables are already loaded in SQL Server — see `docs/data_dictionary.md` for the full schema reference.

| Script | What it does |
|---|---|
| `02_data_quality_checks.sql` | NULL rates, duplicate keys, referential integrity, outlier detection |
| `03_kpi_validation.sql` | Puts all four revenue methods side by side per month with deltas |
| `04_gap_analysis.sql` | Quantifies each gap with business context in the query comments |
| `05_star_schema_views.sql` | Proposed views for Tableau — centralizes KPI logic at the SQL layer |

---

## Notebooks

| Notebook | What it covers |
|---|---|
| `01_current_state_assessment` | Data profile: coverage, distributions, transaction trends across 36 months |
| `02_data_quality_analysis` | Completeness, referential integrity, outlier detection, quality scorecard |
| `03_kpi_gap_analysis` | Revenue comparison across all four methods, monthly and cumulative |
| `04_migration_roadmap` | Initiative prioritization, effort vs. impact, implementation timeline |
| `05_executive_conclusion` | Summary for leadership: key findings, ROI model, recommended architecture |

---

## Documentation

| Document | Purpose |
|---|---|
| `data_dictionary.md` | Schema reference: all 7 tables with columns, types, and assessment notes |
| `AS_IS_Assessment.md` | Current state: tools, processes, data flow, pain points, stakeholder input |
| `Gap_Analysis_Report.md` | Six gaps with business impact and estimated resolution effort |
| `Tableau_Dashboard_Spec.md` | Dashboard requirements for the Tableau implementation (5 pages) |
| `Executive_Summary.md` | Management summary: what was found, what it costs, what to do |

---

## Getting Started

```bash
pip install -r requirements.txt
python generate_data.py
jupyter lab
```

SQL scripts require SQL Server 2019 or later. Each script is standalone and includes comments that explain the business logic alongside the query.

---

## Skills Demonstrated

SQL Server (T-SQL), window functions, CTEs, star schema design — Python (pandas, matplotlib, scipy) — Tableau dashboard requirements and data source design — BI gap analysis, KPI validation, AS-IS/TO-BE documentation — executive communication

---

## Results & Insights

The assessment confirmed the underlying transaction data was reliable — the problem was organizational, not technical. Six specific gaps were identified between the current state and a trustworthy reporting environment:

| Gap | Business Impact | Effort |
|---|---|---|
| Revenue defined differently by each team | $38M cumulative overstatement; broken trust in reporting | 5 days |
| Active client count based on a stale snapshot | 5–15% monthly error in headcount-based decisions | 2 days |
| Sales pipeline never consolidated | 3–5 hrs/week of manual work; no real-time forecast | 4 days |
| Advisor performance visible only quarterly | No early intervention when an advisor is struggling | 3 days |
| Product margin missing from every report | Profitability blind spot in product mix decisions | 1 day |
| Data freshness never tracked | Every report carries implicit, unstated uncertainty | 1 day |

The single largest driver was Finance's revenue method: by including outgoing transactions alongside inbound ones, it overstated monthly revenue by 40–60%, accumulating to roughly $38M over the 36-month review period. Fixing this one definition resolves the discrepancy that had undermined trust in the reporting function for three years.

Beyond the revenue gap, the assessment found around 3,000 pipeline opportunities scattered across five regions with no central source of truth, and a reporting cadence based on a single Monday data pull that could be up to 10 days stale during month-end close. Three analysts were spending an estimated 4 hours each per week on manual reconciliation and distribution, roughly $180,000 a year in labor spent producing reports that still disagreed with each other.

---

## Recommendations

Migrate to Tableau connected to a single SQL Server data warehouse, in three phases:

**1. Weeks 1–4 — Fix the number.** Define revenue in one place, in SQL, and have every dashboard pull from that single definition. This alone eliminates the $38M discrepancy and is the highest-impact, lowest-effort item in the roadmap (5 days of work against the single biggest source of distrust).

**2. Weeks 5–10 — Build visibility.** Centralize the sales pipeline, surface advisor performance across departments in real time, and give management a live view of what's open and what's closing, replacing the manual weekly consolidation.

**3. Weeks 11–16 — Automate what's left.** Move to daily data refreshes instead of a weekly manual pull, and add a product margin view so Finance can finally see profitability by product category, not just revenue by transaction type.

**Why it's worth it:** the current manual reconciliation costs roughly $180k/year in analyst time. The full migration, including licensing, setup and the 16-week implementation, costs about $95k in year one, and the reconciliation overhead drops sharply from year two onward.


**Why it's worth it:** the current manual reconciliation
