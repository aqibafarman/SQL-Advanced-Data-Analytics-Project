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

