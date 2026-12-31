# Olist E-commerce: Late Deliveries, Review Scores and Seller Accountability

## Summary

I analysed the Olist Brazilian e-commerce dataset to find out how review scores change as delivery delays get longer, which routes have the highest late delivery rates, and how much of the delay sellers are accountable for.

- Late orders got a bad review **62.5%** of the time, against **9.3%** for on-time orders.
- Late delivery rates vary widely between routes.
- Sellers are accountable for at most about **22%** of late days on same-state routes and **10%** on cross-state routes.

## Questions

1. Are longer delays linked to lower review scores?
2. Do late delivery rates differ between routes?
3. How much of the delay can sellers be accountable for, on same-state and cross-state orders?

## Data and tools

Source: [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

I did most of the cleaning in pandas and analysed the data with SQL in DuckDB. I saved query results as Parquet files and used Power Query and Power BI to build the charts. I chose Parquet over CSV because it keeps column data types and usually gives smaller files.

Main tables used: `orders`, `order_items`, `order_reviews`, `customers`, `sellers`.

## Data cleaning

- 2,965 orders have no delivery date, so they are excluded from the delivery analysis. 146 of them also have no approval or carrier date (141 canceled, 5 created).
- I checked the `delivery_status` flag against the dates and found no mismatches.
- An order can have several items, sometimes from different sellers. For the seller and route analysis, I combined items into one row per order and kept only single-seller orders.
- Some orders have more than one review. For the state review analysis, I kept one per order, using the lowest score.
- Category names are in Portuguese, and two had no English translation. I added the missing translations and labelled products without a category as `unknown`.

See the [data quality log](data_quality_log.md) for more.

## Definitions

- **Late delivery:** delivered after the estimated delivery date.
- **Bad review:** a review score of 2 or less.
- **Late seller handover:** the seller gave the order to the carrier after the shipping limit date.
- **Route:** seller state to customer state, including deliveries within the same state.
- **Delay groups:** 1-7, 8-14, or more than 14 days after the estimated date.
- **Seller accountable days:** the most days of an order's delay that can be put on the seller's late handover.

Dates are compared by calendar day.

## Findings

### 1. Longer delays are linked to lower review scores

Based on delivered, reviewed orders.

- The median review score for on-time orders is 5 in all 27 states.
- For orders 1-7 days late, it ranges from 1 to 4, and 15 states are at 3 or above.
- For orders 8-14 days late, every state with such orders is at 2 or below.
- Beyond 14 days, all states are at 2 or below except AP (5) and RR (3), which have only 1 and 2 orders in this group.

### 2. Late delivery and bad reviews by state

![Late delivery rate and bad reviews by state](Olist%20Power%20Bi/Screenshot%202026-12-31%20151600.png)

**What it shows:** The left chart shows each state's late delivery rate, split by how late orders were. The right chart splits each state's bad reviews into on-time and late orders.

**Why I chose it:** To see which states have more late deliveries, and how many of their bad reviews are on late orders.

**How to read it:** MA has the highest late rate (about 17%) and PR the lowest (about 4%). In all 17 states shown, 1-7 days is the largest late group. There are more bad reviews on on-time orders than on late orders in 15 of the 17 states. CE and MA are the exceptions.

The charts show the 17 states with 500 or more delivered, reviewed orders.

**Across all 27 states:** only 6.7% of orders were late, and about 68% of bad reviews were on on-time orders. However, late orders were far more likely to get a bad review (62.5% vs 9.3%). This is a strong link, but it doesn't prove that lateness caused each bad review. I haven't analysed why on-time orders got bad reviews.

### 3. Late delivery and seller handover by route

![Late delivery and seller handover by route](Olist%20Power%20Bi/Screenshot%202026-12-31%20151608.png)

**What it shows:** The left chart compares each route's late delivery rate with its late seller handover rate. Both are out of all orders on the route. The right chart shows total and late orders for the same routes.

**Why I chose it:** To see which routes are late more often, and whether late seller handover follows the same pattern.

**How to read it:** SP→RJ has the highest late rate (1,147 of 8,049 orders, about 14%), with late handover at 6%. On some routes, such as PR→SP, the handover rate is higher than the late delivery rate, so a late handover doesn't always mean a late delivery.

The charts show the 15 routes with at least 1,250 delivered, single-seller orders.

### 4. How much of the delay can sellers be accountable for?

| Route type | Late orders | Seller late days as % of late days | Capped at each order's late days |
|---|---|---|---|
| Same state | 1,560 | 34.37% | 21.71% |
| Cross state | 4,961 | 14.41% | 9.57% |

A seller can be later than the order itself, because time is made up afterwards. So I capped each order's seller days at the days the order was late.

Seller lateness covers a larger share of late days on same-state routes, but it is still a minority. This doesn't necessarily mean same-state sellers are late more often. It may be that cross-state orders have more delay from other stages, which I haven't tested.

## Limitations

- The analysis shows which routes are late and how often, but not why. The data has no courier tracking or delay reasons.
- Late delivery is strongly linked to bad reviews, but this doesn't prove it caused them.
- Review results include only delivered orders that have a review. Seller and route results include only delivered, single-seller orders.
- The capped seller share is an upper estimate.

## Next steps

- Check whether customers in states with few or no sellers pay higher than average shipping charges, comparing items of similar weight.
- Check whether cross-state orders pay higher shipping charges than same-state orders, also comparing items of similar weight.

## How I used AI

I came up with the questions and problems to explore, and wrote most of the queries. I used an AI assistant to find errors, suggest fixes (including some query code) and make the queries more reliable. It also helped me pick the soundest questions so I stayed focused, polish the Power BI charts, structure and draft this README from my explanations, and correct the English.

## Repository contents

- [`queries.sql`](queries.sql): main SQL queries (DuckDB)
- Notebook (`.ipynb`): cleaning and analysis
- [`data_quality_log.md`](data_quality_log.md): data problems and decisions
- `Olist Outputs/`: query results
- `Olist Power Bi/`: Power BI file and dashboard images
