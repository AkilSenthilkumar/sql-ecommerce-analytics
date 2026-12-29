-- City performance with share of revenue
SELECT c.city, COUNT(DISTINCT c.customer_id) AS buyers, COUNT(DISTINCT o.order_id) AS orders,
  ROUND(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct)),2) AS revenue,
  ROUND(100.0*SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct))/
        SUM(SUM(oi.quantity*oi.unit_price*(1-oi.discount_pct))) OVER (),1) AS revenue_share_pct
FROM customers c JOIN orders o ON o.customer_id=c.customer_id AND o.status='completed'
JOIN order_items oi ON oi.order_id=o.order_id GROUP BY c.city ORDER BY revenue DESC;
