-- Average order value by month + basket size
WITH basket AS (
  SELECT o.order_id, strftime('%Y-%m',o.order_date) AS month, SUM(oi.quantity) AS units,
    SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct)) AS order_value
  FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
  WHERE o.status='completed' GROUP BY o.order_id)
SELECT month, COUNT(*) AS orders, ROUND(AVG(order_value),2) AS aov, ROUND(AVG(units),2) AS avg_units
FROM basket GROUP BY month ORDER BY month;
