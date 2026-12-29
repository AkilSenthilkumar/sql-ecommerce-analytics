-- Does deeper discount actually lift basket value, or just cut margin?
SELECT CASE WHEN discount_pct=0 THEN '0%' WHEN discount_pct<=0.1 THEN '1-10%'
    WHEN discount_pct<=0.25 THEN '11-25%' ELSE '26%+' END AS discount_band,
  COUNT(*) AS line_items, ROUND(AVG(quantity),2) AS avg_qty,
  ROUND(AVG(quantity*unit_price*(1-discount_pct)),2) AS avg_line_value
FROM order_items oi JOIN orders o ON o.order_id=oi.order_id AND o.status='completed'
GROUP BY discount_band ORDER BY MIN(discount_pct);
