/*
=============================================================
Part to Whole Analysis (MySQL)
=============================================================
*/
## Analyzing how individual part is performing compared to the overall,
## to understand which category has greatest impact on the business

## QUESTION: Which categories contribute the most to overall sales
WITH category_sales as (
select p.category, SUM(s.sales_amount) as total_sales
from gold_fact_sales s
LEFT JOIN gold_dim_products p
ON s.product_key = p.product_key 
GROUP BY p.category
)
select category, total_sales,
	SUM(total_sales) OVER() as overall_sales,
    CONCAT(ROUND((total_sales/SUM(total_sales) OVER() )* 100, 2), '%') as percentage_total
from category_sales
ORDER BY total_sales DESC;

## NOTE: THis query can also be use find the proportion of total orders or total customers
WITH category_sales as (
select p.category, COUNT(s.order_number) as total_orders
from gold_fact_sales s
LEFT JOIN gold_dim_products p
ON s.product_key = p.product_key 
GROUP BY p.category
)
select category, total_orders,
	SUM(total_orders) OVER() as overall_orders,
    CONCAT(ROUND((total_orders/SUM(total_orders) OVER() )* 100, 2), '%') as percentage_total
from category_sales
ORDER BY total_orders DESC;
## Thing to note clothing total sales are just 1.15% but they still generating 15% of orders
