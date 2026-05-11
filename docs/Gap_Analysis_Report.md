# Gap Analysis — BI Modernization
## Meridian Capital Group | Q4 2024

---

## About This Document

After completing the current state assessment, we mapped each identified problem to a specific gap between where the organization is today and where it needs to be. This document summarizes those gaps, their business impact, and what closing each one requires.

Gaps are ordered by priority — the first one should be resolved before anything else because everything downstream depends on having a reliable revenue number.

---

## GAP-01 — Revenue Is Defined Differently by Each Team

**Priority: Resolve first**

Finance, Sales, and Management have been calculating revenue independently, with no shared definition and no reconciliation process. The result is three diverging monthly figures, none of which matches the SQL-validated baseline derived from the actual transaction records.

Finance's method is the furthest off: by summing all transaction volume (including outgoing payments), it overstates revenue by roughly 40–60% every month. The cumulative gap over the 36-month review period is approximately $38 million.

**What needs to happen:** A single revenue definition — inbound transactions only (deposits, interest, and fees) — needs to be established in the data layer and enforced for all dashboards. Once that's done, all three teams pull from the same number automatically. Estimated effort: 5 days.

---

## GAP-02 — Active Client Count Is Based on a Stale Snapshot

**Priority: High**

Finance calculates active client count from the last quarterly HR export. Between exports, the number doesn't change — even if clients close accounts, go dormant, or are newly onboarded. The SQL-validated count, based on actual account activity, diverges from the Excel figure by 5–15% every month.

Staffing decisions and capacity planning have been using the wrong denominator.

**What needs to happen:** Replace the static snapshot with a live filter based on account status in the transaction database. The data to do this already exists — it just isn't being used. Estimated effort: 2 days.

---

## GAP-03 — The Sales Pipeline Has Never Been in One Place

**Priority: High**

Approximately 3,000 open opportunities across five regions exist only in individual advisor spreadsheets. Sales Ops spends 3–5 hours every week manually merging them into a consolidated file for the leadership report. This process introduces errors and produces a view that's already partially outdated by the time it's distributed.

Management has no real-time visibility into what's open, at what stage, or weighted by probability.

**What needs to happen:** A centralized pipeline table that all advisors feed into, replacing the distributed spreadsheets. This enables real-time pipeline reporting by region, stage, and advisor without the manual merge step. Estimated effort: 4 days.

---

## GAP-04 — Advisor Performance Is Only Visible Quarterly

**Priority: Medium**

Win rates, revenue attainment against targets, and open pipeline value per advisor are compiled manually from four department Excel files — once per quarter. There is no ongoing view of how individual advisors are tracking.

The COO explicitly cited this as something that limits their ability to intervene early when an advisor is struggling.

**What needs to happen:** An advisor performance view built on top of the centralized pipeline data, showing win rate, closed revenue, and target attainment in real time. Estimated effort: 3 days.

---

## GAP-05 — Product Margin Is Not Part of Any Report

**Priority: Medium**

Finance tracks revenue by transaction type, not by product. The product catalog — which includes margin percentages — has never been joined to the revenue data. Insurance and card products carry margins of 8–11%, while deposit products sit below 2%, but they're treated identically in every existing report.

Product mix decisions are being made without profitability context.

**What needs to happen:** Join the product master to the pipeline and transaction data. Surface margin by product category in one dashboard page. The data exists — it just hasn't been connected. Estimated effort: 1 day.

---

## GAP-06 — No One Knows How Old the Data Is

**Priority: Low, but easy to fix**

Every report goes out Monday morning based on a manual data pull from the previous week. There is no timestamp, no freshness indicator, no way for a reader to know how current the data is without asking. During month-end close the lag reaches 10 days.

This is a low-severity gap on its own, but it means every report carries implicit uncertainty that the reader has to factor in manually.

**What needs to happen:** Automate the data refresh on a daily schedule and add a "Data as of [date]" label to every dashboard. Estimated effort: 1 day.

---

## Summary

| Gap | Business Impact | Effort |
|---|---|---|
| Revenue definition inconsistency | $38M cumulative overstatement; broken trust in reporting | 5 days |
| Active client count divergence | 5–15% monthly error in headcount-based decisions | 2 days |
| Pipeline fragmentation | 3–5 hrs/week manual work; no real-time forecast | 4 days |
| Advisor performance invisible | No early intervention capability | 3 days |
| Product margin missing | Profitability blind spot in product decisions | 1 day |
| Data freshness not tracked | Implicit uncertainty in every report | 1 day |

**Total estimated effort: 16 days across 3 phases.** The first gap alone accounts for more business impact than all the others combined, and it's not the hardest one to fix.
