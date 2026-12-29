-- One-row KPI summary for the dashboard / README
SELECT COUNT(DISTINCT o.customer_id) AS buyers, COUNT(DISTINCT o.order_id) AS completed_orders,
  ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct)),2) AS total_revenue,
  ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct))/COUNT(DISTINCT o.order_id),2) AS aov
FROM orders o JOIN order_items oi ON oi.order_id=o.order_id WHERE o.status='completed';
