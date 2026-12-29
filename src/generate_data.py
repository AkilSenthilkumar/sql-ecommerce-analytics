"""Deterministic synthetic e-commerce data. No real customer data."""
import random, sqlite3, pathlib
from datetime import date, timedelta
BASE=pathlib.Path(__file__).resolve().parents[1]
CITIES=["Bengaluru","Mumbai","Delhi","Hyderabad","Pune","Chennai","Kolkata","Ahmedabad"]
CHANNELS=["organic","paid_search","social","referral","email"]
CATS={"Electronics":(3000,25000),"Fashion":(500,4000),"Home":(700,8000),"Beauty":(300,2500),"Sports":(600,6000),"Grocery":(100,1500)}
def build(db_path=None, seed=42):
    rng=random.Random(seed)
    db=pathlib.Path(db_path) if db_path else BASE/"data/ecommerce.db"
    db.parent.mkdir(parents=True,exist_ok=True)
    if db.exists(): db.unlink()
    con=sqlite3.connect(db); cur=con.cursor()
    cur.executescript((BASE/"sql/schema.sql").read_text())
    products=[]; pid=0
    for cat,(lo,hi) in CATS.items():
        for i in range(20):
            pid+=1; price=round(rng.uniform(lo,hi),2); cost=round(price*rng.uniform(0.45,0.75),2)
            products.append((pid,f"{cat} Item {i+1}",cat,cost,price))
    cur.executemany("INSERT INTO products VALUES (?,?,?,?,?)",products)
    start=date(2025,1,1); customers=[]
    for cid in range(1,2401):
        signup=start+timedelta(days=rng.randint(0,500))
        customers.append((cid,signup.isoformat(),rng.choice(CITIES),rng.choices(CHANNELS,[30,25,20,15,10])[0]))
    cur.executemany("INSERT INTO customers VALUES (?,?,?,?)",customers)
    oid=0; orders=[]; items=[]
    for cid,signup,_,ch in customers:
        # loyal customers order repeatedly; most order once or twice
        n=rng.choices([1,2,3,4,6,9],[38,26,16,10,6,4])[0]
        d=date.fromisoformat(signup)
        for _ in range(n):
            d=d+timedelta(days=rng.randint(1,90))
            if d>date(2026,6,30): break
            oid+=1; status=rng.choices(["completed","returned","cancelled"],[88,8,4])[0]
            orders.append((oid,cid,d.isoformat(),status,rng.choice(["web","android","ios"])))
            for prod in rng.sample(products,rng.choices([1,2,3],[55,30,15])[0]):
                disc=rng.choices([0,0.05,0.1,0.2,0.35],[40,20,20,12,8])[0]
                items.append((oid,prod[0],rng.randint(1,3),prod[4],disc))
    cur.executemany("INSERT INTO orders VALUES (?,?,?,?,?)",orders)
    cur.executemany("INSERT INTO order_items VALUES (?,?,?,?,?)",items)
    con.commit(); con.close(); return db
if __name__=="__main__": print(build())
