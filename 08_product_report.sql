/*
==================================================================================================
PRODUCT REPORT
==================================================================================================
Objective:
	- This report consolidates key product metrics and behaviors
    
Highlights:
	1. Gather essential fields/columns such as product names, category, subcategory and cost
    b. Product segmentation by revenue to identify High-Performers, low-performers, Mid-Range 
    c. Aggregate product-level metrics:
		- total orders
        - total sales
        - total quantity sold
        - total unique customers
        - customer lifespan
	d. Calculate KPI's:
	    - recency (time since last purchase)
		- average order value
        - average monthly spending
===================================================================================================
*/
##
CREATE OR REPLACE VIEW gold_report_products AS
(
WITH base_query AS
( 
SELECT 
	s.order_number,
    s.order_date,
    s.customer_key,
    s.sales_amount,
    s.quantity,
	p.product_key,
    p.product_name, 
    p.category,
    p.subcategory,
    p.cost
from gold_fact_sales s
LEFT JOIN gold_dim_products p
ON s.product_key = p.product_key
WHERE s.order_date IS NOT NULL AND s.order_date > '0000-00-00'
),
product_aggregations AS (
SELECT 
	product_key, 
    product_name,
    category,
    subcategory,
    cost,
    MAX(order_date) as last_order_date,
	TIMESTAMPDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan_months,
    COUNT(DISTINCT order_number) as total_orders,
    COUNT(DISTINCT customer_key) as total_customers,
    SUM(sales_amount) as total_sales,
    SUM(quantity) as total_quantity,
    ROUND(AVG(CAST(sales_amount AS FLOAT) / NULLIF(quantity,0)),1) as avg_selling_price
FROM base_query
GROUP BY 
    product_key, 
    product_name,
    category,
    subcategory,
    cost
) 
## FINAL QUERY combing all product results into one output
SELECT 
	product_key, 
    product_name,
    category,
    subcategory,
    cost,
    last_order_date,
	TIMESTAMPDIFF(MONTH, last_order_date, CURDATE()) AS recency,
    CASE 
		WHEN total_sales > 50000 THEN 'High Performer'
        WHEN total_sales >= 10000 THEN 'Mid-Rnage'
        ELSE 'Low-Performer'
    END AS product_segment,
	lifespan_months,
    total_orders,
    total_sales,
    total_quantity,
    total_customers,
    avg_selling_price,
    ##Average order revenue
    CASE 
		WHEN total_orders=0 THEN 0
		ELSE total_sales/total_orders
	END avg_order_revenue,
    ## Avverage monthly revenue
    CASE
		WHEN lifespan_months=0 THEN total_sales
        ELSE total_sales /lifespan_months
    END AS avg_monthly_revenue
FROM product_aggregations
)
