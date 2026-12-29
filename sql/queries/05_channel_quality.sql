-- Acquisition channel quality: buyers, revenue per buyer, repeat rate
WITH per_cust AS (
  SELECT c.acquisition_channel, c.customer_id, COUNT(DISTINCT o.order_id) AS orders,
    SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct)) AS revenue
  FROM customers c JOIN orders o ON o.customer_id=c.customer_id AND o.status='completed'
  JOIN order_items oi ON oi.order_id=o.order_id GROUP BY c.acquisition_channel, c.customer_id)
SELECT acquisition_channel, COUNT(*) AS buyers, ROUND(SUM(revenue),2) AS revenue,
  ROUND(AVG(revenue),2) AS revenue_per_buyer,
  ROUND(100.0*SUM(CASE WHEN orders>1 THEN 1 ELSE 0 END)/COUNT(*),1) AS repeat_rate_pct
FROM per_cust GROUP BY acquisition_channel ORDER BY revenue_per_buyer DESC;
