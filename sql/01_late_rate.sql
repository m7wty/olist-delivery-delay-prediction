SELECT order_status,order_delivered_customer_date
 from orders
where order_status = 'delivered'
and order_delivered_customer_date is NULL ;

select * from orders;

SELECT order_status, COUNT(order_status) AS total_orders
FROM orders
GROUP BY order_status 
ORDER BY total_orders DESC;


-- OLD definition (not used): full timestamp comparison -> 8.11%
SELECT COUNT(*) AS total_orders,
  SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
  ROUND(
 (SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) * 100.0) / COUNT(*),2) AS late_rate_pct
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;
  
  -- Exploration only: lists late orders (old timestamp definition)
  SELECT order_delivered_customer_date AS delivered , order_estimated_delivery_date AS estimated 
  FROM orders
  WHERE delivered > estimated;
  
  
-- OFFICIAL definition: date-only comparison -> 6.77%
-- Estimated date has no time (00:00:00), so orders delivered
-- on the due day were wrongly counted as late.
  SELECT
  COUNT(*) AS total_orders,
  SUM(CASE WHEN date(order_delivered_customer_date) > date(order_estimated_delivery_date) 
           THEN 1 ELSE 0 END) AS late_date_only,
  ROUND(( SUM(CASE WHEN date(order_delivered_customer_date) > date(order_estimated_delivery_date) 
           THEN 1 ELSE 0 END) * 100.0) / COUNT(*),2) AS late_rate_pct 	   
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;
  
  