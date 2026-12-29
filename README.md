# SQL E-commerce Analytics

**Business question:** Where does revenue come from, which customers are worth retaining, and where is money leaking (discounts, returns, one-time buyers)?

> Synthetic data only — 2,400 customers, ~5,000 orders over 18 months, generated deterministically in `src/generate_data.py`. No real business data.

## What this demonstrates
- Relational schema design with keys, constraints, and indexes (`sql/schema.sql`)
- 12 production-style SQL queries: CTEs, window functions (`LAG`, `NTILE`, `RANK`), conditional aggregation, self-joins, RFM segmentation (`sql/queries/`)
- A Python runner that builds the SQLite database, executes every query, exports CSVs, draws charts, and writes an insights report
- Unit tests that validate schema integrity, query execution, and KPI reconciliation

## Run it
```bash
python3 src/run_analysis.py        # builds data/ecommerce.db, writes outputs/
python3 -m unittest discover -s tests -v
```
No third-party packages required for the core analysis (matplotlib used for charts if available).

## Key findings (synthetic data — see `outputs/insights.md` after running)
- Revenue is concentrated: the top RFM segment (Champions) is a small share of customers but a disproportionate share of revenue — retention spend should protect this group first.
- Repeat purchase rate and median days-to-second-order quantify how much growth depends on acquisition vs. retention.
- Discount depth correlates with return rate by category, identifying where promotions destroy margin.
- Monthly revenue uses `LAG()` for MoM growth and a 3-month rolling average to separate trend from noise.

## Structure
```
sql/schema.sql            tables, constraints, indexes
sql/queries/*.sql         12 named analytical queries
src/generate_data.py      deterministic synthetic data
src/run_analysis.py       build DB -> run queries -> CSVs, charts, insights
tests/test_ecommerce.py   integrity + reconciliation tests
outputs/                  generated CSVs, charts, insights.md
```
## Limitations
Synthetic data has cleaner patterns than real data; no marketing-cost table, so CAC/LTV:CAC is estimated from order margin only. SQLite dialect — queries port to PostgreSQL with minor date-function changes.
