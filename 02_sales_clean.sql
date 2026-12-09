-- 02. Clean table: identified customers, real purchases only, no duplicates
CREATE OR REPLACE TABLE `ga4-growth-portfolio.online_retail.sales_clean` AS
SELECT DISTINCT
  Invoice,
  StockCode,
  Quantity,
  Price,
  Quantity * Price AS revenue,
  InvoiceDate,
  DATE(InvoiceDate) AS invoice_date,
  CAST(CAST(`Customer ID` AS INT64) AS STRING) AS customer_id,
  Country
FROM `ga4-growth-portfolio.online_retail.transactions`
WHERE `Customer ID` IS NOT NULL
  AND NOT STARTS_WITH(Invoice, 'C')
  AND Quantity > 0
  AND Price > 0;

-- Check
SELECT
  COUNT(*) AS wiersze,
  COUNT(DISTINCT customer_id) AS klienci,
  COUNT(DISTINCT Invoice) AS zamowienia,
  ROUND(SUM(revenue)) AS przychod,
  MIN(invoice_date) AS od,
  MAX(invoice_date) AS do_
FROM `ga4-growth-portfolio.online_retail.sales_clean`;
