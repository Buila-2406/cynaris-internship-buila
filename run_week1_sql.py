"""Execute and verify all Week 1 SQL queries (Days 1-4), export CSVs, and render output screenshots."""
from pathlib import Path
import sqlite3
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).parent
DB_PATH = ROOT / "data" / "practice_project.db"
conn = sqlite3.connect(DB_PATH)


def split_statements(sql_text: str):
    stmts = []
    buf = []
    for line in sql_text.splitlines():
        stripped = line.strip()
        if stripped.startswith("--") or not stripped:
            continue
        buf.append(line)
        if stripped.endswith(";"):
            stmts.append("\n".join(buf).strip())
            buf = []
    if buf:
        stmts.append("\n".join(buf).strip())
    return stmts


def save_table_image(df_list, title: str, out_path: Path):
    out_path.parent.mkdir(parents=True, exist_ok=True)
    heights = [max(2.0, 0.36 * (min(len(df), 8) + 1) + 0.9) for _, df in df_list]
    fig, axes = plt.subplots(
        len(df_list), 1,
        figsize=(12.5, sum(heights) + 0.9),
        gridspec_kw={"height_ratios": heights},
    )
    if len(df_list) == 1:
        axes = [axes]
    fig.patch.set_facecolor("#0f172a")
    fig.suptitle(title, fontsize=14, fontweight="bold", color="#f8fafc", y=0.985)

    for ax, (subtitle, df) in zip(axes, df_list):
        ax.set_facecolor("#0f172a")
        ax.axis("off")
        ax.text(0.0, 0.97, subtitle, fontsize=10.5, fontweight="bold", color="#38bdf8", transform=ax.transAxes, va="top")
        show_df = df.head(8).copy()
        for col in show_df.columns:
            show_df[col] = show_df[col].astype(str).str.slice(0, 26)
        tbl = ax.table(
            cellText=show_df.values,
            colLabels=show_df.columns,
            cellLoc="left",
            bbox=[0.0, 0.03, 1.0, 0.80],
        )
        tbl.auto_set_font_size(False)
        tbl.set_fontsize(7.6)
        for (row, col), cell in tbl.get_celld().items():
            cell.set_edgecolor("#334155")
            if row == 0:
                cell.set_facecolor("#1e293b")
                cell.set_text_props(color="#e2e8f0", fontweight="bold")
            else:
                cell.set_facecolor("#0f172a" if row % 2 else "#172033")
                cell.set_text_props(color="#cbd5e1")

    fig.subplots_adjust(left=0.03, right=0.97, top=0.92, bottom=0.03, hspace=0.22)
    fig.savefig(out_path, dpi=150, facecolor=fig.get_facecolor())
    plt.close(fig)


all_results = {}
for day in [1, 2, 3, 4]:
    sql_path = ROOT / "week-01" / f"day-{day}" / f"queries_day{day}.sql"
    stmts = split_statements(sql_path.read_text(encoding="utf-8"))
    print(f"\n=== DAY {day}: {len(stmts)} SQL statements ===")
    results = []
    for i, stmt in enumerate(stmts, 1):
        df = pd.read_sql_query(stmt, conn)
        print(f"  Statement {i}: {len(df)} rows x {len(df.columns)} cols | cols={list(df.columns)[:6]}")
        results.append(df)
    all_results[day] = results

# Exports
all_results[1][-1].to_csv(ROOT / "week-01" / "day-1" / "q10_null_postal_orders.csv", index=False)
all_results[2][0].to_csv(ROOT / "week-01" / "day-2" / "joined_sales_dimensions.csv", index=False)
all_results[3][-1].to_csv(ROOT / "week-01" / "day-3" / "monthly_revenue_summary.csv", index=False)
all_results[4][5].to_csv(ROOT / "week-01" / "day-4" / "yoy_revenue_comparison.csv", index=False)

# Screenshots from real query outputs
save_table_image(
    [
        ("Project Task: SQLite Tables Loaded & Verified Row Counts", all_results[1][0]),
        ("Q5: NSE 500 IT Companies (ROE >= 15%)", all_results[1][5]),
        ("Q10: Superstore Orders with NULL Postal Code (11 Real Null Rows)", all_results[1][10]),
    ],
    "Week 1 Day 1 — SQLite Verification & SQL Fundamentals Output",
    ROOT / "week-01" / "day-1" / "screenshots" / "output.png",
)

save_table_image(
    [
        ("Q2: Join Cardinality Check (Zero Fan-Out)", all_results[2][1]),
        ("Q3: LEFT JOIN — Regional Sales Summary with Managers", all_results[2][2]),
        ("Q6 vs Q7: Raw Returns Fan-Out Bug (800 rows) vs Clean Fix (296 distinct)", all_results[2][5]),
    ],
    "Week 1 Day 2 — SQL Joins, Cardinality & Fan-Out Fix Output",
    ROOT / "week-01" / "day-2" / "screenshots" / "output.png",
)

save_table_image(
    [
        ("Q1: Overall Superstore KPI Summary", all_results[3][0]),
        ("Q2: Total Revenue, Quantity & Profit Margin by Region", all_results[3][1]),
        ("Q8: NSE 500 Industry Aggregates (COUNT >= 30)", all_results[3][7]),
    ],
    "Week 1 Day 3 — SQL Aggregations, GROUP BY & HAVING Output",
    ROOT / "week-01" / "day-3" / "screenshots" / "output.png",
)

save_table_image(
    [
        ("Q3: Correlated Subquery — Top-Selling Product per Region", all_results[4][2]),
        ("Q6: CTE — Year-over-Year (YoY) Revenue Comparison", all_results[4][5]),
        ("Q7: Window Function — Top Sub-Categories RANK() by Region", all_results[4][6]),
    ],
    "Week 1 Day 4 — Subqueries, CTEs & Window Functions Output",
    ROOT / "week-01" / "day-4" / "screenshots" / "output.png",
)

print("\nAll exports and screenshots created successfully.")
conn.close()
