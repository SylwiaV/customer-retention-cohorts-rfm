-- 01. Data quality check on the raw table
SELECT
  COUNT(*) AS wiersze,
  COUNT(DISTINCT `Customer ID`) AS klienci,
  ROUND(100 * COUNTIF(`Customer ID` IS NULL) / COUNT(*), 1) AS pct_bez_klienta,
  COUNTIF(STARTS_WITH(Invoice, 'C')) AS wiersze_zwrotow,
  COUNTIF(Quantity <= 0) AS ilosc_zero_lub_ujemna,
  COUNTIF(Price <= 0) AS cena_zero_lub_ujemna,
  MIN(InvoiceDate) AS od,
  MAX(InvoiceDate) AS do_
FROM `ga4-growth-portfolio.online_retail.transactions`;
