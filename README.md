# Customer Retention: Monthly Cohorts and RFM Segmentation (BigQuery SQL)
### Cohort retention
Interactive version: [cohort heatmap in Looker Studio](https://datastudio.google.com/s/o9QmVfohr-o)

## Business question
What share of new customers come back to buy again — and which customer segments drive most of the revenue?

**KPI:** month-3 cohort retention (share of a monthly cohort that buys again in month 3 after the first purchase).
**Supporting KPI:** share of revenue from the best RFM segment.

## Data
- Source: [Online Retail II — UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii), downloaded from Kaggle ("Online Retail II UCI") as `online_retail_II.csv` (95 MB)
- A UK-based online retailer selling gifts and homeware, many customers are wholesalers
- **1,067,371 invoice lines**, 1 Dec 2009 – 9 Dec 2011, revenue in GBP
- **Data quality checks (raw data):**
  - 22.8% of lines have no customer ID → cannot be assigned to a cohort, excluded
  - 19,494 cancellation lines (invoice starting with "C"), 22,950 lines with quantity ≤ 0, 6,207 with price ≤ 0 → excluded
  - Exact duplicate lines → removed with `SELECT DISTINCT`
- **Clean table:** 779,423 lines, **5,878 customers, 36,969 orders, £17.37M revenue**

## Method
| Step | What | Why |
|---|---|---|
| Raw → clean | One `CREATE TABLE … AS SELECT` with filters | Analyses read clean data; the raw table stays untouched |
| Cohorts | Customer's first purchase month = cohort; activity measured in months since then | Compares customers acquired at the same time |
| KPI | Weighted M+3 retention, cohorts Jan 2010 – Aug 2011 | Dec 2009 cohort excluded (see Limitations); later cohorts have < 3 months of history |
| RFM | Recency, Frequency, Monetary scored 1–5 with `NTILE(5)`, reference date 10 Dec 2011 | Ranks customers by value and activity, then groups them into segments |

## Tools
Google BigQuery (SQL): CTEs, `DATE_TRUNC`, `DATE_DIFF`, window functions (`FIRST_VALUE`, `NTILE`, `SUM() OVER ()`), `PIVOT`. Excel: conditional formatting (colour scale) for the cohort matrix.

## Results

### Cohort retention
**Month-3 retention: 20.9%** (weighted, 20 cohorts, 4,294 customers).

![Cohort retention matrix](images/01_cohort_retention.png)

### RFM segments
| Segment | Customers | % customers | Revenue (GBP) | % revenue | Avg days since last order | Avg orders |
|---|---:|---:|---:|---:|---:|---:|
| Champions | 1,468 | 25.0% | 12,000,158 | **69.1%** | 20 | 15.7 |
| Loyal | 882 | 15.0% | 2,828,689 | 16.3% | **203** | 8.1 |
| At risk | 461 | 7.8% | 534,048 | 3.1% | 384 | 3.0 |
| New / promising | 439 | 7.5% | 380,597 | 2.2% | 28 | 1.5 |
| Need attention | 1,094 | 18.6% | 1,010,454 | 5.8% | 76 | 2.5 |
| Hibernating | 1,534 | 26.1% | 620,307 | 3.6% | 460 | 1.3 |

![RFM segments](images/02_rfm_segments.png)

## Key insights
1. **One in four customers brings 69% of revenue.** 1,468 Champions order 15.7 times on average and bought 20 days ago. Losing even a small part of this group would cost more than any acquisition campaign could add.
2. **"Loyal" customers are loyal but fading.** They placed 8 orders on average but have been silent for **203 days** — over six months. They account for £2.83M (≈ £3.2k per customer); every 10% won back (≈ 88 customers) represents ≈ £280k of historical value. A segment's name can mislead — check the averages, not the label.
3. **Four in five new customers are not active in month 3 (retention 20.9%), and pre-Christmas cohorts retain half as well.** Cohorts acquired Sep–Dec 2010 reached only 9–13% in month 3. The second purchase is the lever.
4. **The calendar shapes retention as much as cohort age.** Diagonal bands in the matrix show every cohort dropping in January 2011 and rising in autumn 2011 — seasonal buying (wholesalers stocking for Christmas), not cohort quality.

## Recommendation
- **Protect Champions:** VIP programme, priority service, early access to the Christmas range.
- **Win back "Loyal" earlier:** trigger a reactivation offer after ~90 days without an order, before silence reaches 200 days.
- **Second-purchase sequence for new customers** in their first 30 days, especially those acquired in Q4.

## Limitations
- **Left censoring:** data start on 1 Dec 2009, so long-standing customers first appear in the Dec 2009 cohort (retention 33–50% for 12 months) and partly in early 2010 cohorts. Dec 2009 is excluded from the KPI.
- December 2011 has only 9 days → excluded from cohorts (would look like a drop).
- New customers per month fell from ≈ 300 (2010) to ≈ 137 (2011); part of this is the same censoring effect.
- Cancellations are excluded, not netted against purchases → monetary value is gross.
- `NTILE` splits ties (e.g. many customers with one order) arbitrarily; segment rules are a simplified RFM scheme.
- 22.8% of lines have no customer ID → their revenue is outside both analyses.

## What I'd do next
- Revenue retention (net revenue per cohort), not only customer counts
- Cohorts by acquisition quarter and country (UK vs. export)
- Customer lifetime value by RFM segment and expected loss from "Loyal" churn

## Files
- `sql/` — all queries in run order (quality check → clean table → cohorts → KPI → matrix → RFM → summary)
- `images/` — cohort matrix and RFM summary
