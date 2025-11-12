show databases;
use sql_project_1;


SELECT
	order_date,
	TOTAL_SALES,
	SUM(TOTAL_SALES) OVER (
		ORDER BY
			order_date
	) AS Running_total_sales,
	avg(avg_price) OVER (
		ORDER BY
			order_date
	) AS moving_average_price
FROM
	(
		SELECT
			DATE_FORMAT(order_date, '%Y-01-01') AS order_date,
			SUM(sales_amount) AS total_sales,
			AVG(price) AS avg_price
		FROM
			gold_fact
		WHERE
			order_date IS NOT NULL
		GROUP BY
			DATE_FORMAT(order_date, '%Y-01-01')
	) t;




