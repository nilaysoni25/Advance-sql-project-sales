


CREATE VIEW gold.report_customers AS
WITH
	base_query AS (
		/*Base Query : Retrieves core columns from tables */
		SELECT
			f.order_number,
			f.product_key,
			f.order_date,
			f.sales_amount,
			f.quantity,
			c.customer_key,
			c.customer_number,
			concat(c.first_name, ' ', c.last_name) AS customer_name,
			TIMESTAMPDIFF(YEAR, c.birthdate, CURDATE()) AS age
		FROM
			gold_fact f
			LEFT JOIN gold_costumer c ON f.customer_key = c.customer_key
		WHERE
			order_date IS NOT NULL
	),
	customer_aggregation AS (
		/*Customer aggregations : summizes key metrics at the customer level */
		SELECT
			customer_key,
			customer_number,
			customer_name,
			age,
			count(DISTINCT order_number) AS total_orders,
			sum(sales_amount) AS total_sales,
			sum(quantity) AS total_quantity,
			count(DISTINCT product_key) AS total_products,
			Max(order_date) AS last_order_date,
			timestampdiff(MONTH, min(order_date), Max(order_date)) AS lifespan
		FROM
			base_query
		GROUP BY
			customer_key,
			customer_number,
			customer_name,
			age
	)
SELECT
	customer_key,
	customer_number,
	customer_name,
	age,
	CASE
		WHEN age < 20 THEN 'under 20'
		WHEN age BETWEEN 20 AND 29  THEN '20-29'
		WHEN age BETWEEN 30 AND 39  THEN '30-39'
		WHEN age BETWEEN 40 AND 49  THEN '40-49'
		ELSE '50 and above'
	END AS age_group,
	CASE
		WHEN lifespan >= 12
		AND total_sales > 5000 THEN 'VIP'
		WHEN lifespan >= 12
		AND total_sales <= 5000 THEN 'Regular'
		ELSE 'New'
	END AS customer_segment,
	last_order_date,
	TIMESTAMPDIFF(MONTH, last_order_date, curdate()) AS recency,
	total_orders,
	total_sales,
	total_quantity,
	total_products,
	lifespan,
	/*compute average order value(AVD)*/
	CASE
		WHEN total_sales = 0 THEN 0
		ELSE total_sales / total_orders
	END AS avg_order_value,
	/*coumpute average monthly spend*/
	CASE
		WHEN lifespan = 0 THEN total_sales
		ELSE total_sales / lifespan
	END AS avg_monthly_spend
FROM
	customer_aggregation;
	 
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    