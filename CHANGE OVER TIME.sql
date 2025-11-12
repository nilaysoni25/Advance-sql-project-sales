show databases;
use sql_project_1;





SELECT
	YEAR(order_date) AS order_year,
	MONTH(order_date) AS order_month,
	SUM(sales_amount) AS total_sales,
	COUNT(DISTINCT customer_key) AS total_costumers,
	SUM(Quantity) AS total_quantity
FROM
	gold_fact
WHERE
	order_date IS NOT NULL
GROUP BY
	MONTH(order_date),
	YEAR(order_date)
ORDER BY
	MONTH(order_date),
	YEAR(order_date);
