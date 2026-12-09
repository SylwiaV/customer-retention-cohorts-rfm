-- 03. Monthly cohorts: cohort = month of first purchase
CREATE OR REPLACE TABLE `ga4-growth-portfolio.online_retail.cohort_retention` AS
WITH orders AS (
  -- one row = customer active in a given month
  SELECT DISTINCT
    customer_id,
    DATE_TRUNC(invoice_date, MONTH) AS order_month
  FROM `ga4-growth-portfolio.online_retail.sales_clean`
  WHERE invoice_date < '2011-12-01'          -- exclude incomplete December 2011
),
first_month AS (
  SELECT customer_id, MIN(order_month) AS cohort_month
  FROM orders
  GROUP BY customer_id
),
activity AS (
  SELECT
    f.cohort_month,
    DATE_DIFF(o.order_month, f.cohort_month, MONTH) AS month_number,
    o.customer_id
  FROM orders AS o
  JOIN first_month AS f USING (customer_id)
)
SELECT
  cohort_month,
  month_number,
  COUNT(DISTINCT customer_id) AS active_customers,
  FIRST_VALUE(COUNT(DISTINCT customer_id))
    OVER (PARTITION BY cohort_month ORDER BY month_number) AS cohort_size,
  ROUND(100 * COUNT(DISTINCT customer_id)
    / FIRST_VALUE(COUNT(DISTINCT customer_id))
      OVER (PARTITION BY cohort_month ORDER BY month_number), 1) AS retention_pct
FROM activity
GROUP BY cohort_month, month_number;
