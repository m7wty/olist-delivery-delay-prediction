# olist-delivery-delay-prediction
Predicting late deliveries on Olist e-commerce orders using SQL, Python, and ML.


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