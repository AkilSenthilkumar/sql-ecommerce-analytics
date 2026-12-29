import pathlib, sqlite3, sys, tempfile, unittest
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parents[1]/"src"))
from generate_data import build
BASE=pathlib.Path(__file__).resolve().parents[1]
class TestEcommerce(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp=tempfile.mkdtemp(); cls.con=sqlite3.connect(build(pathlib.Path(cls.tmp)/"t.db"))
    def test_tables_populated(self):
        for t in ["customers","products","orders","order_items"]:
            self.assertGreater(self.con.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0],0,t)
    def test_no_orphan_items(self):
        n=self.con.execute("SELECT COUNT(*) FROM order_items oi LEFT JOIN orders o ON o.order_id=oi.order_id WHERE o.order_id IS NULL").fetchone()[0]
        self.assertEqual(n,0)
    def test_all_queries_execute(self):
        files=sorted((BASE/"sql/queries").glob("*.sql")); self.assertEqual(len(files),12)
        for f in files: self.assertGreater(len(self.con.execute(f.read_text()).fetchall()),0,f.name)
    def test_kpi_reconciles(self):
        rev=self.con.execute((BASE/"sql/queries/12_kpi_summary.sql").read_text()).fetchone()[2]
        direct=self.con.execute("SELECT ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct)),2) FROM orders o JOIN order_items oi ON oi.order_id=o.order_id WHERE o.status='completed'").fetchone()[0]
        self.assertAlmostEqual(rev,direct,places=2)
    def test_rfm_shares_sum_to_100(self):
        rows=self.con.execute((BASE/"sql/queries/02_rfm_segmentation.sql").read_text()).fetchall()
        self.assertAlmostEqual(sum(r[3] for r in rows),100.0,delta=0.6)
if __name__=="__main__": unittest.main()
