show tables;

use sql_project_1;



WITH
	yearly_product_sales AS (
		SELECT
			year(f.order_date) AS order_year,
			p.product_name,
			SUM(f.sales_amount) AS CURRENT_SALES
		FROM
			GOLD_FACT f
			LEFT JOIN GOLD_PRODUCT p ON f.product_key = p.product_key
		WHERE
			order_date IS NOT NULL
		GROUP BY
			YEAR(f.ORDER_DATE),
			p.PRODUCT_NAME
	)
SELECT
	order_year,
	product_name,
	current_sales,
	avg(current_sales) OVER (
		PARTITION BY
			product_name
	) avg_sales,
	current_sales - avg(current_sales) OVER (
		PARTITION BY
			product_name
	) diff_avg,
	CASE
		WHEN current_sales - avg(current_sales) OVER (
			PARTITION BY
				product_name
		) > 0 THEN 'Above Avg'
		WHEN current_sales - avg(current_sales) OVER (
			PARTITION BY
				product_name
		) < 0 THEN 'Below Avg'
		ELSE 'Avg'
	END avg_change,
	LAG(current_sales) OVER (
		PARTITION BY
			PRODUCT_NAME
		ORDER BY
			order_year
	) py_sales,
	current_sales - 	LAG(current_sales) OVER (
		PARTITION BY
			PRODUCT_NAME
		ORDER BY
			order_year
	) as diff_py,
	CASE
		WHEN current_sales - LAG(current_sales) OVER (
		PARTITION BY
			PRODUCT_NAME
		ORDER BY
			order_year) > 0 THEN 'INCREASE'
		WHEN current_sales - LAG(current_sales) OVER (
		PARTITION BY
			PRODUCT_NAME
		ORDER BY
			order_year ) < 0 THEN 'DECREASE'
		ELSE 'NO CHANGE'
	END py_change
FROM
	yearly_product_sales
ORDER BY
	product_name,
	order_year