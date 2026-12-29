-- Previously frequent buyers gone quiet (>120 days): win-back target list size
WITH cust AS (
  SELECT customer_id, COUNT(*) AS orders, MAX(order_date) AS last_order
  FROM orders WHERE status='completed' GROUP BY customer_id)
SELECT COUNT(*) AS churn_risk_customers, ROUND(AVG(orders),1) AS avg_past_orders
FROM cust WHERE orders>=3 AND julianday('2026-06-30')-julianday(last_order)>120;
