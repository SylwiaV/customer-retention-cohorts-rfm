-- 07. RFM segment summary
SELECT
  segment,
  COUNT(*) AS klienci,
  ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_klientow,
  CAST(ROUND(SUM(monetary)) AS INT64) AS przychod_gbp,
  ROUND(100 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS pct_przychodu,
  CAST(ROUND(AVG(recency_days)) AS INT64) AS sr_dni_od_zakupu,
  ROUND(AVG(frequency), 1) AS sr_zamowien
FROM `ga4-growth-portfolio.online_retail.rfm`
GROUP BY segment
ORDER BY segment;
