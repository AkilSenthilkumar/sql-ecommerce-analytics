-- Category revenue, gross margin and return leakage
SELECT p.category, COUNT(DISTINCT o.order_id) AS orders,
  ROUND(SUM(CASE WHEN o.status='completed' THEN oi.quantity*oi.unit_price*(1-oi.discount_pct) ELSE 0 END),2) AS net_revenue,
  ROUND(SUM(CASE WHEN o.status='completed' THEN oi.quantity*(oi.unit_price*(1-oi.discount_pct)-p.unit_cost) ELSE 0 END),2) AS gross_margin,
  ROUND(100.0*SUM(CASE WHEN o.status='returned' THEN 1 ELSE 0 END)/COUNT(*),1) AS return_rate_pct,
  ROUND(AVG(oi.discount_pct)*100,1) AS avg_discount_pct
FROM order_items oi JOIN orders o ON o.order_id=oi.order_id JOIN products p ON p.product_id=oi.product_id
GROUP BY p.category ORDER BY gross_margin DESC;
