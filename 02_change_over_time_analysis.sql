/*-------------------------------------------------------------------------------------------------
1) Trends over time
-------------------------------------------------------------------------------------------------
*/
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
