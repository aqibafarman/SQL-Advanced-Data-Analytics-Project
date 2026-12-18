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


