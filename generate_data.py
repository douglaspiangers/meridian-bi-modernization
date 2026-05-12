# Recreates the source datasets locally from the structure documented in
# docs/data_dictionary.md. In production these records come from the core
# banking platform and CRM via the monthly IT export to the shared drive.

import pandas as pd
import numpy as np
from pathlib import Path
import warnings
warnings.filterwarnings("ignore")

np.random.seed(42)
RAW = Path("data/raw")
RAW.mkdir(parents=True, exist_ok=True)

# ── Reference data
REGIONS    = ["Northeast", "Southeast", "Midwest", "Southwest", "West"]
SEGMENTS   = ["Retail", "Private", "Corporate"]
SEG_WEIGHTS = [0.60, 0.25, 0.15]
CHANNELS   = ["Online", "Mobile", "Branch", "ATM"]
CH_WEIGHTS  = [0.38, 0.32, 0.18, 0.12]
DEPARTMENTS = ["Retail Banking", "Private Banking", "Investment Advisory", "Insurance"]
ACCT_TYPES  = ["Checking", "Savings", "Investment", "Insurance"]

FIRST_NAMES = [
    "James","John","Robert","Michael","William","David","Richard","Joseph","Thomas","Charles",
    "Mary","Patricia","Jennifer","Linda","Barbara","Elizabeth","Susan","Jessica","Sarah","Karen",
    "Daniel","Matthew","Anthony","Mark","Donald","Steven","Paul","Andrew","Kenneth","Joshua",
    "Emily","Amanda","Stephanie","Rebecca","Sharon","Laura","Cynthia","Dorothy","Amy","Angela",
    "Ryan","Brian","Kevin","Gary","Jason","Jeffrey","Frank","Scott","Eric","Stephen",
    "Michelle","Lisa","Nancy","Betty","Helen","Sandra","Donna","Carol","Ruth","Shirley"
]
LAST_NAMES = [
    "Smith","Johnson","Williams","Brown","Jones","Garcia","Miller","Davis","Rodriguez","Martinez",
    "Hernandez","Lopez","Gonzalez","Wilson","Anderson","Thomas","Taylor","Moore","Jackson","Martin",
    "Lee","Perez","Thompson","White","Harris","Sanchez","Clark","Ramirez","Lewis","Robinson",
    "Walker","Young","Allen","King","Wright","Scott","Torres","Nguyen","Hill","Flores",
    "Green","Adams","Nelson","Baker","Hall","Rivera","Campbell","Mitchell","Carter","Roberts"
]

# ── Advisors (50)
n_adv = 50
adv_ids = [f"ADV{str(i+1).zfill(3)}" for i in range(n_adv)]
advisors = pd.DataFrame({
    "advisor_id":     adv_ids,
    "first_name":     np.random.choice(FIRST_NAMES, n_adv),
    "last_name":      np.random.choice(LAST_NAMES,  n_adv),
    "department":     np.random.choice(DEPARTMENTS, n_adv, p=[0.35, 0.25, 0.25, 0.15]),
    "region":         np.random.choice(REGIONS, n_adv),
    "hire_date":      pd.to_datetime(
                          np.random.randint(
                              pd.Timestamp("2015-01-01").value // 10**9,
                              pd.Timestamp("2023-06-01").value // 10**9,
                              n_adv
                          ), unit="s"
                      ).strftime("%Y-%m-%d"),
    "revenue_target": np.random.randint(800_000, 2_500_000, n_adv),
})
advisors.to_csv(RAW / "advisors.csv", index=False)
print(f"advisors.csv       {len(advisors):>6,} rows")

# ── Products (30)
product_specs = [
    ("Personal Loan",        "Loan",       5.8), ("Auto Loan",             "Loan",       4.2),
    ("Mortgage",             "Loan",       2.9), ("Business Loan",         "Loan",       6.1),
    ("Student Loan",         "Loan",       3.5), ("Line of Credit",        "Loan",       7.4),
    ("Term Life Insurance",  "Insurance",  9.2), ("Whole Life Insurance",  "Insurance", 11.5),
    ("Auto Insurance",       "Insurance",  8.7), ("Home Insurance",        "Insurance",  7.9),
    ("Health Insurance",     "Insurance", 10.3), ("Disability Insurance",  "Insurance",  9.8),
    ("Equity Fund",          "Investment", 1.8), ("Fixed Income Fund",     "Investment", 1.2),
    ("Money Market Fund",    "Investment", 0.9), ("Balanced Portfolio",    "Investment", 2.1),
    ("Retirement Account",   "Investment", 1.5), ("ESG Portfolio",         "Investment", 2.4),
    ("Visa Platinum",        "Card",       6.5), ("Visa Infinite",         "Card",       8.2),
    ("Mastercard Gold",      "Card",       5.9), ("Corporate Card",        "Card",       7.1),
    ("Travel Card",          "Card",       6.8), ("Cashback Card",         "Card",       5.4),
    ("Savings Account",      "Deposit",    1.1), ("CD 12-Month",           "Deposit",    2.3),
    ("CD 24-Month",          "Deposit",    2.8), ("CD 36-Month",           "Deposit",    3.1),
    ("High-Yield Savings",   "Deposit",    1.9), ("Checking Account",      "Deposit",    0.4),
]
products = pd.DataFrame(product_specs, columns=["product_name", "category", "margin_pct"])
products.insert(0, "product_id", [f"PR{str(i+1).zfill(3)}" for i in range(len(products))])
products["active"] = True
products.to_csv(RAW / "products.csv", index=False)
print(f"products.csv       {len(products):>6,} rows")

# ── Clients (2,000)
n_cli = 2_000
cli_ids = [f"CL{str(i+1).zfill(5)}" for i in range(n_cli)]
seg_arr = np.random.choice(SEGMENTS, n_cli, p=SEG_WEIGHTS)
clients = pd.DataFrame({
    "client_id":        cli_ids,
    "first_name":       np.random.choice(FIRST_NAMES, n_cli),
    "last_name":        np.random.choice(LAST_NAMES,  n_cli),
    "age":              np.random.randint(22, 76, n_cli),
    "segment":          seg_arr,
    "region":           np.random.choice(REGIONS, n_cli),
    "account_open_date": pd.to_datetime(
                             np.random.randint(
                                 pd.Timestamp("2018-01-01").value // 10**9,
                                 pd.Timestamp("2024-01-01").value // 10**9,
                                 n_cli
                             ), unit="s"
                         ).strftime("%Y-%m-%d"),
    "status":           np.random.choice(["Active","Active","Active","Active","Active",
                                          "Active","Active","Inactive","Dormant","Inactive"], n_cli),
    "advisor_id":       np.random.choice(adv_ids, n_cli),
})
clients.to_csv(RAW / "clients.csv", index=False)
print(f"clients.csv        {len(clients):>6,} rows")

# ── Accounts (4,500)
n_acc = 4_500
acct_ids = [f"AC{str(i+1).zfill(6)}" for i in range(n_acc)]
acct_cli = np.random.choice(cli_ids, n_acc)
acct_type_arr = np.random.choice(ACCT_TYPES, n_acc, p=[0.30, 0.25, 0.25, 0.20])
balance_map = {"Checking": (500, 15_000), "Savings": (1_000, 50_000),
               "Investment": (5_000, 250_000), "Insurance": (0, 5_000)}
balances = np.array([
    np.random.uniform(*balance_map[t]) for t in acct_type_arr
]).round(2)

accounts = pd.DataFrame({
    "account_id":   acct_ids,
    "client_id":    acct_cli,
    "account_type": acct_type_arr,
    "balance":      balances,
    "open_date":    pd.to_datetime(
                        np.random.randint(
                            pd.Timestamp("2018-01-01").value // 10**9,
                            pd.Timestamp("2024-01-01").value // 10**9,
                            n_acc
                        ), unit="s"
                    ).strftime("%Y-%m-%d"),
    "status":       np.random.choice(["Active","Active","Active","Active","Closed"], n_acc),
})
accounts.to_csv(RAW / "accounts.csv", index=False)
print(f"accounts.csv       {len(accounts):>6,} rows")

# ── Transactions (80,000)  —  2022-01-01 to 2024-12-31
n_txn = 80_000
txn_types  = ["Credit","Debit","Fee","Interest","Transfer"]
txn_weights = [0.30, 0.38, 0.10, 0.10, 0.12]
categories_map = {
    "Credit":   ["Salary Deposit","Client Transfer In","Loan Disbursement","Investment Return","Other Credit"],
    "Debit":    ["Rent","Utilities","Groceries","Dining","Retail Purchase","Healthcare","Education","Travel"],
    "Fee":      ["Monthly Fee","Overdraft Fee","Wire Fee","Card Annual Fee","Early Closure Fee"],
    "Interest": ["Savings Interest","Investment Yield","CD Interest","Bond Coupon"],
    "Transfer": ["Internal Transfer","Wire Transfer","ACH Transfer","Interbank Transfer"],
}
amount_map = {
    "Credit":   (200,  8_000),
    "Debit":    (10,   3_000),
    "Fee":      (5,    300),
    "Interest": (1,    500),
    "Transfer": (50,   20_000),
}

txn_dates = pd.to_datetime(
    np.random.randint(
        pd.Timestamp("2022-01-01").value // 10**9,
        pd.Timestamp("2025-01-01").value // 10**9,
        n_txn
    ), unit="s"
)
txn_type_arr = np.random.choice(txn_types, n_txn, p=txn_weights)
txn_amounts  = np.array([
    round(np.random.uniform(*amount_map[t]), 2) for t in txn_type_arr
])
txn_categories = [
    np.random.choice(categories_map[t]) for t in txn_type_arr
]

transactions = pd.DataFrame({
    "transaction_id":   [f"TXN{str(i+1).zfill(8)}" for i in range(n_txn)],
    "account_id":       np.random.choice(acct_ids, n_txn),
    "date":             txn_dates.strftime("%Y-%m-%d"),
    "transaction_type": txn_type_arr,
    "amount":           txn_amounts,
    "category":         txn_categories,
    "channel":          np.random.choice(CHANNELS, n_txn, p=CH_WEIGHTS),
})
transactions.to_csv(RAW / "transactions.csv", index=False)
print(f"transactions.csv   {len(transactions):>6,} rows")

# ── Sales Pipeline (3,000)
STAGES = ["Prospecting","Qualification","Proposal","Negotiation","Closed Won","Closed Lost"]
STAGE_W = [0.20, 0.18, 0.20, 0.15, 0.17, 0.10]
n_opp = 3_000
stage_arr = np.random.choice(STAGES, n_opp, p=STAGE_W)
prob_map = {
    "Prospecting": (5, 20), "Qualification": (20, 40), "Proposal": (40, 60),
    "Negotiation": (60, 80), "Closed Won": (100, 100), "Closed Lost": (0, 0),
}
created_ts = np.random.randint(
    pd.Timestamp("2022-01-01").value // 10**9,
    pd.Timestamp("2024-10-01").value // 10**9,
    n_opp
)
created_dates = pd.to_datetime(created_ts, unit="s")

def closed_date(created, stage):
    if stage in ("Closed Won", "Closed Lost"):
        delta = np.random.randint(30, 180)
        return (created + pd.Timedelta(days=int(delta))).strftime("%Y-%m-%d")
    return ""

pipeline = pd.DataFrame({
    "opportunity_id":    [f"OPP{str(i+1).zfill(5)}" for i in range(n_opp)],
    "client_id":         np.random.choice(cli_ids, n_opp),
    "product_id":        np.random.choice(products["product_id"].values, n_opp),
    "stage":             stage_arr,
    "amount":            np.random.randint(5_000, 500_000, n_opp),
    "probability":       [
                             prob_map[s][0] if prob_map[s][0] == prob_map[s][1]
                             else np.random.randint(*prob_map[s])
                             for s in stage_arr
                         ],
    "assigned_advisor":  np.random.choice(adv_ids, n_opp),
    "created_date":      created_dates.strftime("%Y-%m-%d"),
    "closed_date":       [closed_date(d, s) for d, s in zip(created_dates, stage_arr)],
    "region":            np.random.choice(REGIONS, n_opp),
})
pipeline.to_csv(RAW / "sales_pipeline.csv", index=False)
print(f"sales_pipeline.csv {len(pipeline):>6,} rows")

# ── Excel KPI Legacy Reports (36 months × 3 teams = 108 rows)
# Each team used a different revenue definition, producing three diverging numbers:
#   Finance  → total transaction volume (inflated — double-counts debits)
#   Sales    → Closed Won opportunities only
#   Mgmt     → Closed Won + 70% of open pipeline weighted by probability

txn_df = transactions.copy()
txn_df["date"] = pd.to_datetime(txn_df["date"])
txn_df["month"] = txn_df["date"].dt.to_period("M")

pipe_df = pipeline.copy()
pipe_df["created_date"] = pd.to_datetime(pipe_df["created_date"])
pipe_df["closed_date"]  = pd.to_datetime(pipe_df["closed_date"], errors="coerce")
pipe_df["month"]        = pipe_df["created_date"].dt.to_period("M")

months = pd.period_range("2022-01", "2024-12", freq="M")
records = []
for m in months:
    txn_m  = txn_df[txn_df["month"] == m]
    pipe_m = pipe_df[pipe_df["month"] == m]

    finance_rev = round(txn_m["amount"].sum(), 2)
    sales_rev   = round(pipe_m[pipe_m["stage"] == "Closed Won"]["amount"].sum(), 2)
    open_pipe   = pipe_m[~pipe_m["stage"].isin(["Closed Won","Closed Lost"])]
    mgmt_rev    = round(sales_rev + (open_pipe["amount"] * open_pipe["probability"] / 100).sum() * 0.70, 2)
    new_accts   = int(np.random.randint(15, 80))
    active_cli  = int(clients[clients["status"] == "Active"].shape[0] + np.random.randint(-30, 30))

    for team, rev, note in [
        ("Finance",    finance_rev, "Sum of all transaction volume"),
        ("Sales",      sales_rev,   "Closed Won opportunities only"),
        ("Management", mgmt_rev,    "Closed Won + 70% weighted pipeline"),
    ]:
        records.append({
            "report_month":            str(m),
            "reporting_team":          team,
            "total_revenue_reported":  rev,
            "active_clients_reported": active_cli + np.random.randint(-10, 10),
            "new_accounts_reported":   new_accts  + np.random.randint(-5, 5),
            "avg_transaction_value":   round(txn_m["amount"].mean(), 2) if len(txn_m) > 0 else 0,
            "methodology_note":        note,
        })

excel_kpi = pd.DataFrame(records)
excel_kpi.to_csv(RAW / "excel_kpi_reports.csv", index=False)
print(f"excel_kpi_reports  {len(excel_kpi):>6,} rows")
print("\nAll datasets saved to data/raw/")
