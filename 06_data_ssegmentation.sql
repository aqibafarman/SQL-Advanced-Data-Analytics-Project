/*
=============================================================
Data Segmentation
=============================================================
*/
## Segement products into cost ranges and count how many products fall into each category
WITH product_segment AS (
select product_key, product_name, cost,
	CASE 
      WHEN  cost < 100 THEN 'Below 100'
	  WHEN cost between 100 and 500 THEN '100-500'
      WHEN cost between 500 AND 1000 THEN '500-1000'
	  ELSE 'Above 1000'
   END cost_range
from gold_dim_products
)
SELECT cost_range, count(product_key) as total_products
from  product_segment
group by cost_range
order by total_products DESC
;

## GROUP customers based on their spending behavior
## VIP: At least 12 months of history and spending more than 5000
## REGULAR: At least 12 months of history but spending 5000 or less
## NEW: Lifespan less than 12 months
WITH customer_spending as (
SELECT c.customer_key, SUM(s.sales_amount) as total_spending,
	MIN(order_date) as first_order,
    MAX(order_date) as last_order,
    TIMESTAMPDIFF(MONTH, MIN(order_date), MAX(order_date)) as lifespan_months
FROM gold_fact_sales s  
LEFT JOIN gold_dim_customers c 
ON s.customer_key = c.customer_key
WHERE s.order_date IS NOT NULL AND s.order_date > '0000-00-00'
GROUP BY c.customer_key
order by SUM(s.sales_amount) DESC 
) 
SELECT 
	CASE 
		WHEN lifespan_months >= '12' AND total_spending > 5000 THEN 'VIP'
		WHEN lifespan_months >= '12' AND total_spending <= 5000 THEN 'Regular'
        ELSE 'NEW'
	END customer_segment,
    COUNT(customer_key) as total_customers
from customer_spending
GROUP BY customer_segment
ORDER BY total_customers DESC
;
