-- Monthly revenue, MoM growth and 3-month rolling average (window functions)
WITH monthly AS (
  SELECT strftime('%Y-%m', o.order_date) AS month,
         COUNT(DISTINCT o.order_id) AS orders,
         ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct)),2) AS revenue
  FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
  WHERE o.status='completed' GROUP BY month)
SELECT month, orders, revenue,
  ROUND(100.0*(revenue-LAG(revenue) OVER (ORDER BY month))/LAG(revenue) OVER (ORDER BY month),1) AS mom_growth_pct,
  ROUND(AVG(revenue) OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2) AS rolling_3m_avg
FROM monthly ORDER BY month;
