# Meridian Capital Group — BI Modernization

A full-cycle Data Business Analyst project covering BI environment assessment, KPI gap analysis, SQL data modeling, and Tableau dashboard specification for a mid-market financial services company migrating from Excel to Tableau + SQL Server.

---

## Business Context

The analytics team was engaged to assess the current BI environment after leadership identified that three departments — Finance, Sales, and Management — were consistently reporting different revenue figures for the same period. The engagement spanned a 36-month historical review and produced a prioritized modernization roadmap.

**Core finding:** The divergence was not caused by bad data. The underlying transaction, client, and pipeline records were structurally sound. The root cause was the absence of a shared KPI definition and a single reporting platform.

---

## Project Structure

```
meridian-bi-modernization/
├── data/
│   └── raw/                    ← source datasets (7 tables)
├── sql/
│   ├── 01_ddl_create_tables.sql
│   ├── 02_data_quality_checks.sql
│   ├── 03_kpi_validation.sql
│   ├── 04_gap_analysis.sql
│   └── 05_star_schema_views.sql
├── notebooks/
│   ├── 01_current_state_assessment.ipynb
│   ├── 02_data_quality_analysis.ipynb
│   ├── 03_kpi_gap_analysis.ipynb
│   ├── 04_migration_roadmap.ipynb
│   └── 05_executive_conclusion.ipynb
├── docs/
│   ├── AS_IS_Assessment.md
│   ├── Gap_Analysis_Report.md
│   ├── Tableau_Dashboard_Spec.md
│   └── Executive_Summary.md
├── generate_data.py
└── requirements.txt
```

---

## Datasets

| File | Rows | Description |
|---|---|---|
| `clients.csv` | 2,000 | Client master: segment, region, age, status, assigned advisor |
| `accounts.csv` | 4,500 | Account ledger: type, balance, open date, status |
| `transactions.csv` | 80,000 | Transaction history (2022-2024): type, amount, category, channel |
| `products.csv` | 30 | Product catalog: category, margin % |
| `sales_pipeline.csv` | 3,000 | Opportunity pipeline: stage, amount, probability, advisor |
| `advisors.csv` | 50 | Advisor roster: department, region, revenue target |
| `excel_kpi_reports.csv` | 108 | 36 months × 3 teams — legacy Excel KPI reports with diverging methodologies |

To regenerate the datasets:
```bash
python generate_data.py
```

---

## SQL Scripts (SQL Server T-SQL)

| Script | Purpose |
|---|---|
| `01_ddl_create_tables.sql` | Full schema with constraints, FKs, and indexes |
| `02_data_quality_checks.sql` | NULLs, duplicates, referential integrity, outlier detection |
| `03_kpi_validation.sql` | Side-by-side: Finance vs. Sales vs. Management vs. SQL baseline |
| `04_gap_analysis.sql` | Six documented gaps with delta quantification |
| `05_star_schema_views.sql` | Certified semantic layer views ready for Tableau connection |

---

## Notebooks

| Notebook | Key Output |
|---|---|
| `01_current_state_assessment` | Full data profile: coverage, distributions, transaction trends |
| `02_data_quality_analysis` | Quality scorecard per table, referential integrity checks |
| `03_kpi_gap_analysis` | 36-month revenue comparison, root cause attribution, $ cumulative gap |
| `04_migration_roadmap` | Effort × impact prioritization, Gantt timeline, dependency matrix |
| `05_executive_conclusion` | Management-ready summary: key findings, ROI model, architecture |

---

## Key Findings

| Finding | Evidence | Impact |
|---|---|---|
| Finance overstated revenue (double-counted debits) | 40-60% monthly overstatement vs. SQL baseline | Critical — wrong KPI in board presentations |
| Active client count diverged 5-15% monthly | Static snapshot vs. live account activity | High — incorrect staffing decisions |
| ~3,000 pipeline opportunities not consolidated | Distributed regional spreadsheets | High — no sales forecast accuracy |
| Advisor win rates not tracked cross-functionally | No unified view existed | Medium — delayed performance reviews |
| Product margin invisible to Finance | Product master never joined | Medium — suboptimal product mix decisions |
| 3-5 day reporting lag | Manual Monday refresh cycle | Low — stale data in weekly meetings |

---

## Tools & Skills

| Area | Tool / Skill |
|---|---|
| Database | SQL Server (T-SQL), star schema design, window functions, CTEs |
| Analytics | Python, pandas, matplotlib, scipy |
| BI Platform | Tableau (dashboard specification, calculated fields, certified data sources) |
| Documentation | Gap analysis, AS-IS/TO-BE assessment, executive communication |
| Data Modeling | Fact/dimension tables, semantic layer views, KPI certification |

---

## Tableau Dashboards

Five dashboard pages fully specified in `docs/Tableau_Dashboard_Spec.md`:

1. **Executive Overview** — Revenue KPIs, MoM trend, client health summary
2. **Client Portfolio** — Segment breakdown, engagement status, churn risk treemap
3. **Sales Pipeline** — Funnel, win rates, advisor leaderboard by region
4. **Product Performance** — Margin by category, revenue vs. margin scatter
5. **BI Health Scorecard** — Historical discrepancy chart, gap resolution tracker

---

## Getting Started

```bash
# Install dependencies
pip install -r requirements.txt

# Generate datasets
python generate_data.py

# Open notebooks
jupyter lab
```

SQL scripts are designed for SQL Server 2019+. Each script is self-contained and includes inline comments explaining the business context for each query.

---

## Documentation

| Document | Description |
|---|---|
| `AS_IS_Assessment.md` | Current state: tools, processes, stakeholder quotes, risk matrix |
| `Gap_Analysis_Report.md` | Six gaps with root cause, quantification, and resolution path |
| `Tableau_Dashboard_Spec.md` | Full Tableau spec: layout, calculated fields, connection setup |
| `Executive_Summary.md` | One-page management summary with ROI projection |
