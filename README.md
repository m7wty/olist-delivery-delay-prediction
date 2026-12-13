# olist-delivery-delay-prediction
Predicting late deliveries on Olist e-commerce orders using SQL, Python, and ML.


## Data decisions

- **Scope:** only orders with `order_status = 'delivered'` (96,478). Other statuses have no delivery outcome yet.
- **Excluded:** 8 delivered orders with a NULL delivery date (<0.01%) -> 96,470 orders analyzed.
- **Late definition:** `date(order_delivered_customer_date) > date(order_estimated_delivery_date)`. The estimated date has no time part, so a full-timestamp comparison wrongly flags 1,292 same-day deliveries as late (6.77% vs 8.11%).
- **Leakage:** `order_reviews` is excluded from features (written after delivery). Only information known at purchase time is used.
- **Multi-item orders:** ~10% of orders have more than one row in `order_items`, and 1.3% (1,278) involve more than one seller. Items will be aggregated to one row per order.
- **Join safety:** 775 orders have no items, none of them delivered, so joining with `order_items` loses no delivered orders.
- **Data quality note:** 6 canceled orders have a delivery date (ignored, since we filter on delivered).