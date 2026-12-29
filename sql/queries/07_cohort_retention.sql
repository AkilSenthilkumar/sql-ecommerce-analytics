-- Monthly signup cohort: buyers active in each later month (retention triangle, long form)
WITH cohort AS (SELECT customer_id, strftime('%Y-%m', signup_date) AS cohort_month FROM customers)
SELECT c.cohort_month,
  CAST((strftime('%Y',o.order_date)-strftime('%Y',c.cohort_month||'-01'))*12
       + strftime('%m',o.order_date)-strftime('%m',c.cohort_month||'-01') AS INTEGER) AS months_since_signup,
  COUNT(DISTINCT o.customer_id) AS active_buyers
FROM cohort c JOIN orders o ON o.customer_id=c.customer_id AND o.status='completed'
GROUP BY c.cohort_month, months_since_signup HAVING months_since_signup BETWEEN 0 AND 11
ORDER BY c.cohort_month, months_since_signup;
