# Current State Assessment — Meridian Capital Group
**BI Environment Review | Q4 2024**

---

## Overview

This document captures the state of the reporting environment as found at the start of the BI modernization engagement. The goal was to understand how the business currently produces analytical outputs, where the data lives, and what's causing the inconsistencies that have been surfacing in leadership meetings.

The assessment covered three months of interviews and a technical review of the datasets maintained by Finance, Sales, and HR. No new data was collected — everything here reflects what was already in use.

---

## How Reporting Works Today

There is no central analytics platform. Each department maintains its own Excel workbooks, refreshes them manually, and distributes them by email on Monday mornings. There's no shared data layer between these files, and no agreed process for reconciling differences when the numbers don't match.

The flow looks roughly like this:

```
Core Banking System
       │
       │  Monthly CSV export (manual, done by IT)
       ▼
  IT Shared Drive
       │
       ├──► Finance Analyst ──► Excel KPI workbook ──► Email to leadership
       │              │
       │              └──► Manual adjustments ──► Revenue_Report_FINAL_v3.xlsx
       │
       ├──► Sales Team ──► Individual pipeline spreadsheets (one per advisor)
       │              │
       │              └──► Sales Ops consolidates manually ──► Email to leadership
       │
       └──► HR ──► Advisor roster (updated quarterly)

  Leadership
       └──► Receives three separate emails, reconciles manually
```

The IT export from the core banking system happens once a month. Everything downstream depends on that single pull.

---

## Data Inventoried

| Dataset | Where it lives | Who maintains it | How often it's updated |
|---|---|---|---|
| Client master | Finance Excel | Finance team | Weekly |
| Account ledger | Finance Excel | Finance team | After monthly IT export |
| Transaction history | CSV from core banking | IT | Monthly |
| Sales pipeline | Individual advisor spreadsheets | Each advisor | Daily (per advisor) |
| Advisor roster | HR Excel | HR | Quarterly |
| Monthly KPI reports | Finance / Sales / Mgmt Excel | Each team independently | Monthly |

One thing that stood out: the transaction history is only extracted once a month, but the sales pipeline is being updated daily at the advisor level. These two datasets were never connected — Sales has no visibility into what clients are actually doing in their accounts, and Finance has no visibility into what's in the pipeline.

---

## Pain Points

### Revenue numbers don't agree

This is the issue that prompted the engagement. Finance, Sales, and Management have each been reporting a "Total Revenue" figure, and they've never matched. The table below shows how each team calculates it:

| Team | How they calculate revenue | The problem |
|---|---|---|
| Finance | Sum of all transaction volume | Counts outgoing payments alongside incoming ones — inflates the figure by 40–60% |
| Sales | Closed Won deals from the pipeline | Captures new business only; misses interest, fees, and recurring income |
| Management | Closed Won + 70% of weighted open pipeline | Mixes confirmed revenue with projections in the same line |

No one was doing this maliciously — each methodology made sense from that team's perspective. But the result is that leadership has been looking at three different numbers every month and picking one.

> *"We've had three board meetings where Finance and Sales walked in with completely different numbers. At some point the CFO just stopped asking for the revenue slide."*
> — Head of Finance

### The pipeline has never been in one place

There are roughly 3,000 open opportunities across five regions. They live in individual Excel files, one per advisor. Every week, Sales Ops manually copies them into a consolidated sheet for the Monday report. The process takes between 3 and 5 hours, and errors get introduced during the copy.

> *"I update mine every day. But by the time management sees it, it could already be out of date — and I don't always know what got changed in the merge."*
> — Senior Sales Advisor, Northeast

### Advisor performance is only reviewed quarterly

Individual win rates, revenue attainment against targets, and open pipeline value per advisor are not visible in real time. This data sits across four department-level Excel files owned by department heads and only gets compiled for the quarterly performance review.

> *"If an advisor is having a bad quarter, I usually find out at the quarterly review. I'd rather know in week six."*
> — Chief Operating Officer

### The data is always a few days old

Reports go out Monday morning based on a data pull from the previous week. Any decision made after Wednesday is working from information that's already 5–7 days old. During month-end close the lag can reach 10 days.

### Product margin has never been part of the revenue conversation

Finance reports revenue by transaction type — deposits, loans, fees. The margin each product generates has never been joined to the revenue data. Insurance and card products carry significantly higher margins than deposit products, but they're treated the same in every report.

---

## Risks

| Risk | How likely | What happens if it does |
|---|---|---|
| Wrong KPI used in a board-level decision | Already happening | Strategic decisions made on bad numbers |
| Advisor underperformance missed until quarterly review | Medium | Missed targets, no early intervention |
| Pipeline consolidation error causes forecast miss | High — manual process | Sales forecast off by material amount |
| File lost or corrupted on shared drive | Low | Depends on most recent backup — weekly at best |
