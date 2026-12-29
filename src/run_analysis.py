"""Build DB, run every SQL query, export CSVs/charts/insights."""
import csv, pathlib, sqlite3, sys
sys.path.insert(0,str(pathlib.Path(__file__).parent))
from generate_data import build
BASE=pathlib.Path(__file__).resolve().parents[1]
def main():
    db=build(); out=BASE/"outputs"; out.mkdir(exist_ok=True)
    con=sqlite3.connect(db); con.row_factory=sqlite3.Row; results={}
    for f in sorted((BASE/"sql/queries").glob("*.sql")):
        rows=[dict(r) for r in con.execute(f.read_text())]; results[f.stem]=rows
        with open(out/(f.stem+".csv"),"w",newline="") as fh:
            if rows:
                wr=csv.DictWriter(fh,fieldnames=rows[0].keys()); wr.writeheader(); wr.writerows(rows)
        print(f.stem, len(rows),"rows")
    kpi=results["12_kpi_summary"][0]; rep=results["03_repeat_purchase"][0]; rfm=results["02_rfm_segmentation"]
    champ=next((r for r in rfm if r["segment"]=="Champions"),{})
    lines=["# Insights (synthetic data)","",
      f"- Buyers: {kpi['buyers']:,} | Completed orders: {kpi['completed_orders']:,} | Revenue: INR {kpi['total_revenue']:,.0f} | AOV: INR {kpi['aov']:,.0f}",
      f"- Repeat rate: {rep['repeat_rate_pct']}% of buyers order again; median {rep['median_days_to_2nd']} days to second order. A day-{max(7,(rep['median_days_to_2nd'] or 30)//2)} nudge targets buyers before the median.",
      f"- Champions: {champ.get('customers','?')} customers drive {champ.get('revenue_share_pct','?')}% of revenue. Protect with early access/service, not blanket discounts.",
      "- See 04_category_margin_returns.csv for where discount depth and returns eat margin; cap promotions there first.",
      "- See 05_channel_quality.csv: shift spend toward channels with high revenue-per-buyer AND repeat rate, not just cheap signups.",
      "","> Synthetic data generated in src/generate_data.py (seed 42). Method demonstration only."]
    (out/"insights.md").write_text("\n".join(lines)+"\n")
    try:
        import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
        m=results["01_monthly_revenue_growth"]
        plt.figure(figsize=(10,4)); plt.plot([r["month"] for r in m],[r["revenue"] for r in m],marker="o")
        plt.plot([r["month"] for r in m],[r["rolling_3m_avg"] for r in m],label="3m rolling avg")
        plt.xticks(rotation=45,ha="right"); plt.ylabel("Revenue (INR)"); plt.title("Monthly revenue (synthetic)"); plt.legend(); plt.tight_layout()
        plt.savefig(out/"monthly_revenue.png",dpi=150); plt.close()
        plt.figure(figsize=(7,4)); plt.bar([r["segment"] for r in rfm],[r["revenue_share_pct"] for r in rfm])
        plt.ylabel("Revenue share %"); plt.title("RFM segment revenue share (synthetic)"); plt.tight_layout()
        plt.savefig(out/"rfm_segments.png",dpi=150); plt.close()
    except ImportError: print("matplotlib not available; charts skipped")
    print("Wrote",out)
if __name__=="__main__": main()
