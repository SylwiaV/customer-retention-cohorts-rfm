-- 05. Cohort matrix (cohort x month 0-12) for the heatmap
SELECT *
FROM (
  SELECT
    FORMAT_DATE('%Y-%m', cohort_month) AS kohorta,
    cohort_size AS klienci,
    month_number,
    retention_pct
  FROM `ga4-growth-portfolio.online_retail.cohort_retention`
  WHERE month_number <= 12
)
PIVOT (
  MAX(retention_pct) FOR month_number IN
  (0 AS M0, 1 AS M1, 2 AS M2, 3 AS M3, 4 AS M4, 5 AS M5, 6 AS M6,
   7 AS M7, 8 AS M8, 9 AS M9, 10 AS M10, 11 AS M11, 12 AS M12)
)
ORDER BY kohorta;
