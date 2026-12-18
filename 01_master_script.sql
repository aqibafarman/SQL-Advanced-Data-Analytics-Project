/*
=============================================================
Create Database, Schema, and Tables (MySQL)
=============================================================
*/

DROP DATABASE IF EXISTS DataWarehouseAnalytics;
CREATE DATABASE DataWarehouseAnalytics;
USE DataWarehouseAnalytics;

RENAME TABLE `gold.dim_customers` to gold_dim_customers;
select* from gold_dim_customers;
select* from gold_fact_sales;

# analyzing sales performance over time

#total sales by day 
select order_date , SUM(sales_amount) as total_sales
from gold_fact_sales
where order_date IS NOT NULL 
	AND order_date >'0000-00-00' 
GROUP BY order_date
order by order_date ASC;

#total sales by year 
select YEAR(order_date) AS order_year , 
	SUM(sales_amount) as total_sales, count(distinct customer_key) as total_customers,
    SUM(quantity) as total_quantity
from gold_fact_sales
where order_date IS NOT NULL 
	AND order_date >'0000-00-00' 
GROUP BY YEAR(order_date) 
order by YEAR(order_date)  ASC;

#total sales by month
select YEAR(order_date) AS order_year,
	MONTH(order_date) AS order_month , 
	SUM(sales_amount) as total_sales, count(distinct customer_key) as total_customers,
    SUM(quantity) as total_quantity
from gold_fact_sales
where order_date IS NOT NULL 
	AND order_date >'0000-00-00' 
GROUP BY YEAR(order_date) , MONTH(order_date)
order by YEAR(order_date), MONTH(order_date);

# FORMATING THE MONTH AND YEAR
select DATE_FORMAT(order_date, '%Y-%m-01') AS order_date,
	SUM(sales_amount) as total_sales, count(distinct customer_key) as total_customers,
    SUM(quantity) as total_quantity
from gold_fact_sales
where order_date IS NOT NULL 
	AND order_date >'0000-00-00' 
GROUP BY DATE_FORMAT(order_date, '%Y-%m-01') 
order by DATE_FORMAT(order_date, '%Y-%m-01');

/*
=============================================================
Commulative Analysis (MySQL)
=============================================================
*/
## Calculate total sales per month and the running total of sales over time##
select order_date, total_sales ,
	SUM(total_sales) OVER(order by order_date) as running_total_sales
from 
(
select DATE_FORMAT(order_date, '%Y-%m-01') as order_date , sum(sales_amount) as total_sales
FROM gold_fact_sales
where order_date IS NOT NULL 
	AND order_date >'0000-00-00' 
group by DATE_FORMAT(order_date, '%Y-%m-01') 
) as t
;

## calcuating total sales by year and commulative sales
select order_date, total_sales ,
	SUM(total_sales) OVER(order by order_date) as running_total_sales
from 
(
select DATE_FORMAT(order_date, '%Y') as order_date , sum(sales_amount) as total_sales
FROM gold_fact_sales
where order_date IS NOT NULL 
	AND order_date >'0000-00-00' 
group by DATE_FORMAT(order_date, '%Y') 
) as t
;

## calcuating moving average of price with commulative sales
select order_date, total_sales ,
	SUM(total_sales) OVER(order by order_date) as running_total_sales,
    avg(avg_price) OVER(order by order_date) as moving_average_price
from 
(
select DATE_FORMAT(order_date, '%Y') as order_date , sum(sales_amount) as total_sales,
	avg(price) as avg_price
FROM gold_fact_sales
where order_date IS NOT NULL 
	AND order_date >'0000-00-00' 
group by DATE_FORMAT(order_date, '%Y')
) as t
;

/*
=============================================================
Performance Analysis (MySQL)
=============================================================
*/

## Analyzing yearly performance of products by comparing their sales 
## to both average sales performance of products and previous years sales

select YEAR(s.order_date) as order_year,
	p.product_name, SUM(s.sales_amount) AS current__sales
from gold_fact_sales s
LEFT JOIN gold_dim_products p
ON p.product_key = s.product_key
GROUP BY YEAR(s.order_date), p.product_name
;

##
WITH yearly_product_sales AS (
select YEAR(s.order_date) as order_year,
	p.product_name, SUM(s.sales_amount) AS current_sales
from gold_fact_sales s
LEFT JOIN gold_dim_products p
ON p.product_key = s.product_key
where s.order_date IS NOT NULL AND order_date > '0000-00-00'
GROUP BY YEAR(s.order_date), p.product_name
)
SELECT order_year, product_name, current_sales,
	AVG(current_sales) OVER(PARTITION BY product_name) as avg_sales,
    current_sales - AVG(current_sales) OVER(PARTITION BY product_name) as diff_avg,
    CASE WHEN current_sales - AVG(current_sales) OVER(PARTITION BY product_name) > 0 THEN 'Above_Avg'
         WHEN current_sales - AVG(current_sales) OVER(PARTITION BY product_name) < 0 THEN 'Below_Avg'
         ELSE 'Avg'
	END avg_change,
    ##YEAR OVER YEAR ANALYSIS
    LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) as py_sales,
    current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) AS diff_py,
    CASE WHEN current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) > 0 THEN 'Increase'
         WHEN current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) < 0 THEN 'Decrease'
         ELSE 'No Change'
	END py_diff
from yearly_product_sales
ORDER BY product_name, order_year
;
### NOTE: To check month over month analysis, Change YEAR to MONTH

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

