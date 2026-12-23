# Olist Late-Delivery Prediction

Can we tell at purchase time that an order is likely to arrive late?
Flagging risky orders early would let a marketplace warn customers or
follow up with sellers before the promised date is missed.

**Status:** data preparation is done. EDA and modelling are next.

## Key numbers

| Metric | Value |
|---|---|
| Delivered orders analyzed | 96,470 |
| Late orders | 6,534 (6.77%) |
| On-time orders | 89,936 |

The target is imbalanced, so accuracy alone would be misleading.
The model will be judged on precision, recall and PR-AUC for late orders.

## Project structure

- `sql/`: late definition, table exploration, building the clean dataset
- `data/orders_clean.csv`: one row per delivered order
- `notebooks/`: loading and describing the data

## How to run

1. Install the libraries: `pip install pandas jupyter`
2. Open `notebooks/01_load_and_describe.ipynb` and run all cells.

To rebuild the dataset from scratch:

1. Download the *Brazilian E-Commerce Public Dataset by Olist* from Kaggle.
2. Import the CSV files into SQLite as `orders`, `customers`, `order_items`,
   `order_payments`, `order_reviews`, `products`, `sellers`, `geolocation`
   and `category_translation`.
3. Run `sql/04_build_orders_clean.sql` and export the result to
   `data/orders_clean.csv`.

## Next steps

- EDA: late rate by customer state, month and freight cost
- Baseline model, evaluated with precision, recall and PR-AUC

## Data decisions

- **Scope:** only orders with `order_status = 'delivered'` (96,478). Other statuses have no delivery outcome yet.
- **Excluded:** 8 delivered orders with a NULL delivery date (<0.01%) -> 96,470 orders analyzed.
- **Late definition:** `date(order_delivered_customer_date) > date(order_estimated_delivery_date)`. The estimated date has no time part, so a full-timestamp comparison wrongly flags 1,292 same-day deliveries as late (6.77% vs 8.11%).
- **Leakage:** `order_reviews` is excluded from features (written after delivery). Only information known at purchase time is used.
- Items are aggregated to one row per order.
- **Join safety:** 775 orders have no items, none of them delivered, so joining with `order_items` loses no delivered orders.
- **Data quality note:** 6 canceled orders have a delivery date (ignored, since we filter on delivered).
- **Order aggregation:** `order_items` is reduced to one row per order (`n_items`, `n_sellers`, `total_price`, `total_freight`). Main seller/product = the priciest item in the order (relies on SQLite's bare-column behavior with `MAX`; a documented limitation). Multi-seller orders are kept and flagged by `n_sellers`.
- **Missing category:** 1,358 orders (1.4%) have no product category. Kept as `unknown`: their late rate (7.14%) is close to the rest (6.77%).
- **Output:** `data/orders_clean.csv` has 96,470 rows, one per order. `order_delivered_customer_date` is kept for the label and EDA only and must not be used as a model feature.
