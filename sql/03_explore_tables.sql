-- Exploration: row counts, order status, NULLs, key uniqueness

-- 1) Row count per table (all imported fully)
SELECT 'orders' AS tbl, COUNT(*) AS n FROM orders
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation;

-- 2) NULL dates per order status.
-- Finding: only 8 delivered orders have no delivery date -> excluded.
SELECT order_status, COUNT(*) AS n_orders,
  SUM(order_approved_at IS NULL) AS no_approved,
  SUM(order_delivered_carrier_date IS NULL) AS no_carrier,
  SUM(order_delivered_customer_date IS NULL) AS no_customer_date
FROM orders
GROUP BY order_status
ORDER BY n_orders DESC;

-- 3) order_id is unique in orders (99,441 = 99,441)
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT order_id) AS unique_orders
FROM orders;

-- 4) Customers per state (SP alone is ~42%; small states have <100 orders)
SELECT customer_state, COUNT(*) AS n_customers
FROM customers
GROUP BY customer_state
ORDER BY n_customers DESC;

-- 5) order_items: rows per order (an order can have several items)
SELECT items_per_order, COUNT(*) AS n_orders
FROM (
  SELECT order_id, COUNT(*) AS items_per_order
  FROM order_items
  GROUP BY order_id
)
GROUP BY items_per_order
ORDER BY items_per_order;

-- 6) order_items: distinct sellers per order
SELECT sellers_per_order, COUNT(*) AS n_orders
FROM (
  SELECT order_id, COUNT(DISTINCT seller_id) AS sellers_per_order
  FROM order_items
  GROUP BY order_id
)
GROUP BY sellers_per_order
ORDER BY sellers_per_order;

-- 7) Orders with no rows in order_items, by status (775 expected)
SELECT o.order_status, COUNT(*) AS n_orders
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL
GROUP BY o.order_status
ORDER BY n_orders DESC;