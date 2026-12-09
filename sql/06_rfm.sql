-- 06. RFM scores (1-5) and segments; reference date = day after last transaction
CREATE OR REPLACE TABLE `ga4-growth-portfolio.online_retail.rfm` AS
WITH customer AS (
  SELECT
    customer_id,
    DATE_DIFF(DATE '2011-12-10', MAX(invoice_date), DAY) AS recency_days,
    COUNT(DISTINCT Invoice) AS frequency,
    ROUND(SUM(revenue), 2) AS monetary
  FROM `ga4-growth-portfolio.online_retail.sales_clean`
  GROUP BY customer_id
),
scored AS (
  SELECT
    *,
    NTILE(5) OVER (ORDER BY recency_days DESC) AS r,  -- long ago = 1, recent = 5
    NTILE(5) OVER (ORDER BY frequency) AS f,
    NTILE(5) OVER (ORDER BY monetary) AS m
  FROM customer
)
SELECT
  *,
  CASE
    WHEN r >= 4 AND f >= 4 THEN '1 Champions'
    WHEN f >= 4 THEN '2 Loyal'
    WHEN r <= 2 AND f >= 3 THEN '3 At risk'
    WHEN r >= 4 AND f <= 2 THEN '4 New / promising'
    WHEN r <= 2 AND f <= 2 THEN '6 Hibernating'
    ELSE '5 Need attention'
  END AS segment
FROM scored;
