-- 04. KPI: weighted month-3 retention
-- Dec 2009 excluded (left censoring); cohorts after Aug 2011 lack 3 months of history
SELECT
  ROUND(100 * SUM(active_customers) / SUM(cohort_size), 1) AS retencja_m3_pct,
  SUM(cohort_size) AS klienci_w_kohortach,
  COUNT(*) AS liczba_kohort
FROM `ga4-growth-portfolio.online_retail.cohort_retention`
WHERE month_number = 3
  AND cohort_month BETWEEN '2010-01-01' AND '2011-08-01';
