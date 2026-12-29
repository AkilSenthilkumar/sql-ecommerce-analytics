-- Repeat rate + median days to second order (self-join on order sequence)
WITH ranked AS (
  SELECT customer_id, order_date, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS rn
  FROM orders WHERE status='completed'),
pairs AS (SELECT a.customer_id, CAST(julianday(b.order_date)-julianday(a.order_date) AS INTEGER) AS days_to_2nd
  FROM ranked a JOIN ranked b ON b.customer_id=a.customer_id AND b.rn=2 WHERE a.rn=1)
SELECT (SELECT COUNT(DISTINCT customer_id) FROM ranked) AS buyers,
  (SELECT COUNT(*) FROM pairs) AS repeat_buyers,
  ROUND(100.0*(SELECT COUNT(*) FROM pairs)/(SELECT COUNT(DISTINCT customer_id) FROM ranked),1) AS repeat_rate_pct,
  (SELECT days_to_2nd FROM pairs ORDER BY days_to_2nd LIMIT 1 OFFSET (SELECT COUNT(*)/2 FROM pairs)) AS median_days_to_2nd;
