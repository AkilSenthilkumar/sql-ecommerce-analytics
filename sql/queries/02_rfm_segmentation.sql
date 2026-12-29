-- RFM segmentation with NTILE scoring (recency inverted)
WITH cust AS (
  SELECT c.customer_id,
    CAST(julianday('2026-06-30')-julianday(MAX(o.order_date)) AS INTEGER) AS recency_days,
    COUNT(DISTINCT o.order_id) AS frequency,
    ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct)),2) AS monetary
  FROM customers c JOIN orders o ON o.customer_id=c.customer_id AND o.status='completed'
  JOIN order_items oi ON oi.order_id=o.order_id GROUP BY c.customer_id),
scored AS (SELECT *, NTILE(5) OVER (ORDER BY recency_days DESC) AS r,
  NTILE(5) OVER (ORDER BY frequency) AS f, NTILE(5) OVER (ORDER BY monetary) AS m FROM cust)
SELECT CASE WHEN r>=4 AND f>=4 THEN 'Champions' WHEN r>=3 AND f>=3 THEN 'Loyal'
  WHEN r<=2 AND f>=3 THEN 'At Risk' WHEN r=1 AND f=1 THEN 'Lost' ELSE 'Regular' END AS segment,
  COUNT(*) AS customers, ROUND(SUM(monetary),2) AS revenue,
  ROUND(100.0*SUM(monetary)/SUM(SUM(monetary)) OVER (),1) AS revenue_share_pct
FROM scored GROUP BY segment ORDER BY revenue DESC;
