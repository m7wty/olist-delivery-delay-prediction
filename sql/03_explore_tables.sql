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
