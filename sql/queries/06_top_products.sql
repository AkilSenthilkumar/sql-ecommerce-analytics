-- Top 15 products by margin with category rank
WITH prod AS (
  SELECT p.category, p.product_name, SUM(oi.quantity) AS units,
    ROUND(SUM(oi.quantity*(oi.unit_price*(1-oi.discount_pct)-p.unit_cost)),2) AS margin
  FROM order_items oi JOIN orders o ON o.order_id=oi.order_id AND o.status='completed'
  JOIN products p ON p.product_id=oi.product_id GROUP BY p.category, p.product_name)
SELECT *, RANK() OVER (PARTITION BY category ORDER BY margin DESC) AS rank_in_category
FROM prod ORDER BY margin DESC LIMIT 15;
