-- Phase 1: one row per delivered order with late flag
-- Only features known at purchase time + label (is_late)
WITH items_agg AS (
    SELECT
        order_id,
        COUNT(*)                  AS n_items,
        COUNT(DISTINCT seller_id) AS n_sellers,
        SUM(price)                AS total_price,
        SUM(freight_value)        AS total_freight,
        seller_id                 AS main_seller_id,    -- seller of the priciest item (SQLite bare-column behavior with MAX)
        product_id                AS main_product_id,   -- priciest item
        MAX(price)                AS max_item_price
    FROM order_items
    GROUP BY order_id
)
SELECT
    o.order_id,
    c.customer_state,
    s.seller_state,
    a.main_seller_id,
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
    a.n_items,
    a.n_sellers,
    a.total_price,
    a.total_freight,
    o.order_purchase_timestamp,
    o.order_estimated_delivery_date,
    CAST(julianday(date(o.order_estimated_delivery_date))
       - julianday(date(o.order_purchase_timestamp)) AS INTEGER) AS promised_days,
    o.order_delivered_customer_date,   -- label/EDA only, NOT a model feature
    CASE WHEN date(o.order_delivered_customer_date) > date(o.order_estimated_delivery_date)
         THEN 1 ELSE 0 END AS is_late
FROM orders AS o
INNER JOIN customers AS c ON o.customer_id = c.customer_id
INNER JOIN items_agg AS a ON o.order_id = a.order_id
LEFT JOIN  sellers   AS s ON a.main_seller_id = s.seller_id
LEFT JOIN  products  AS p ON a.main_product_id = p.product_id
LEFT JOIN  category_translation AS t
           ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;