# BI Modernization — Executive Summary
## Meridian Capital Group | Q4 2024

---

## Background

For the past three years, the Finance, Sales, and Management teams have each produced their own monthly revenue report — using different numbers. The spread between the highest and lowest figure in a given month reached 60% on more than one occasion, and board-level discussions have repeatedly stalled because no one could agree on which report to reference.

This assessment was commissioned to find out why, and what to do about it.

The short answer: the data itself is in good shape. The problem is that there's no agreed definition of what "revenue" means, no shared platform, and no process that ensures all three teams are looking at the same number.

---

## What We Found

The core issue is that each team has been calculating revenue differently:

- **Finance** adds up every transaction that touches an account — including outgoing payments. This inflates the figure by roughly 40–60% each month because money leaving accounts is counted alongside money coming in.
- **Sales** counts only closed deals from the pipeline, which captures new business but misses recurring income like interest and fees.
- **Management** blends closed deals with a weighted estimate of the open pipeline, mixing confirmed revenue with projections in the same row.

When we ran the same calculation against the underlying transaction data, none of the three matched. Finance was consistently the furthest off.

Beyond the revenue issue, the assessment identified five additional gaps. The pipeline has never existed as a single file — each advisor maintains their own spreadsheet, and Sales Ops spends several hours every week consolidating them manually before sending to management. Advisor win rates and revenue targets are tracked in four separate department files and only compiled for the quarterly review. And every report is based on a Monday data pull, meaning any decision made later in the week is working from data that's already several days old.

---

## The Numbers

Across the 36 months reviewed:

- 80,000 transactions processed across 2,000 client accounts
- Finance's method overstated revenue by approximately **$38 million** in cumulative terms compared to the SQL-calculated baseline
- ~3,000 pipeline opportunities across 5 regions, none of them in one place
- Reporting lag averaged 3–5 days, reaching 10 days during month-end close

---

## What We're Recommending

Move to Tableau connected to a SQL Server data warehouse, with three phases:

**Weeks 1–4 — Get the numbers right.** Define revenue in one place, in SQL, and make every dashboard pull from that single definition. This alone eliminates the discrepancy that's been undermining trust in the reports for three years.

**Weeks 5–10 — Build visibility.** Centralize the pipeline, surface advisor performance across departments, and give management a live view of what's open and what's closing.

**Weeks 11–16 — Automate the rest.** Daily refreshes replace the Monday manual pull. A product margin view gives Finance the profitability angle they've been missing.

---

## What It Costs

Three analysts are currently spending an estimated 4 hours each per week on manual reconciliation and report distribution. That's roughly $180,000 in labor annually, on work that produces conflicting outputs.

The migration — licensing, setup, and the 16-week implementation — runs around $95,000 in year one. By year two the reconciliation overhead drops significantly. By year three the operation is running leaner than it is today, with better information.

---

## Bottom Line

The revenue discrepancy is fixable in under a week of technical work. Everything else follows from there. The longer this stays unresolved, the more it erodes confidence in the reporting function — and the harder it becomes to have a reliable conversation about where the business actually stands.
