/*
==================================================================================================
CUSTOMER REPORT
==================================================================================================
Objective:
	- This report consolidates key customer metrics and behaviors
    
Highlights:
	1. Gather essential fields/columns such as customer names, sales, orders
    b. Customer segmentation based on purchasing behavior and age groups
    c. Aggregate customer-level metrics:
		-total orders
        - total sales
        - total products
        - customer lifespan
	d. Calculate KPI's:
	    - recency (time since last purchase)
		- average order value
        - average monthly spending
===================================================================================================
*/
/*-------------------------------------------------------------------------------------------------
1) Extracting Required columns from tables
-------------------------------------------------------------------------------------------------
*/
CREATE OR REPLACE VIEW gold_report_customers AS
(
WITH base_query AS 
(
select
	s. order_number,
    s.product_key,
    s.order_date,
    s.sales_amount,
    s.quantity,
    s.price,
    c.customer_key,
    c.customer_number,
    CONCAT(c.first_name, " ", c.last_name) as customer_name,
    TIMESTAMPDIFF(YEAR, birthdate, CURDATE()) AS customer_age
FROM gold_fact_sales s
LEFT JOIN gold_dim_customers c
ON c.customer_key = s.customer_key
WHERE s.order_date IS NOT NULL AND s.order_date > '0000-00-00'
),
## Query for customer segmentations
customer_aggregation AS
(
select 
     customer_key,
     customer_number,
     customer_name,
     customer_age,
     COUNT(distinct order_number) as total_orders,
     SUM(sales_amount) as total_sales,
     COUNT(DISTINCT product_key) as total_products,
     SUM(quantity) as total_quantity,
     MAX(order_date) as last_order_date,
     TIMESTAMPDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan_months
FROM base_query
GROUP BY 
     customer_key,
     customer_number,
     customer_name,
     customer_age
)
# query for final results
SELECT 
	 customer_key,
     customer_number,
     customer_name,
     customer_age,
     CASE 
		WHEN customer_age < 20 THEN 'Under 20'
        WHEN customer_age BETWEEN 20 AND 29 THEN '20-29'
        WHEN customer_age BETWEEN 30 AND 39 THEN '30-39'
        WHEN customer_age BETWEEN 40 AND 49 THEN '40-49'
        ELSE '50 and above'
	 END age_group,
     CASE 
		WHEN lifespan_months >= '12' AND total_sales > 5000 THEN 'VIP'
		WHEN lifespan_months >= '12' AND total_sales <= 5000 THEN 'Regular'
        ELSE 'NEW'
	END customer_segment,
     total_orders,
     total_sales,
     total_quantity,
     total_products,
     last_order_date,
     TIMESTAMPDIFF(MONTH, last_order_date, CURDATE()) AS recency,
     lifespan_months,
     #coumputing average order value
     CASE 
		WHEN total_orders = 0 THEN 0
        ELSE total_sales/ total_orders 
	 END avg_order_value,
    ## Compute monthly spend
    CASE 
		WHEN lifespan_months = 0 THEN total_sales
        ELSE total_sales/ lifespan_months 
	 END avg_monthly_spend    
from customer_aggregation
)
;
SELECT 
	customer_segment,
    COUNT(customer_number) AS total_customer,
    sum(total_sales) AS total_sales
FROM gold_report_customers
group by customer_segment
;
    