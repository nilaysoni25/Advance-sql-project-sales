/* Base query: retrieve core columns from gold_fact and gold_product */
WITH base_query AS (
    SELECT
        f.order_number,
        f.order_date,
        f.customer_key,
        f.sales_amount,
        f.quantity,
        p.product_key,
        p.product_name,
        p.category,
        p.subcategory,
        p.cost
    FROM
        gold_fact f
        LEFT JOIN gold_product p ON f.product_key = p.product_key
    WHERE
        f.order_date IS NOT NULL
),
product_aggregations AS (
    /* Product aggregations: summarize key metrics at the product level */
    SELECT
        product_key,
        product_name,
        category,
        subcategory,
        cost,
        TIMESTAMPDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan,
        MAX(order_date) AS last_sales_date,
        COUNT(DISTINCT order_number) AS total_orders,
        COUNT(DISTINCT customer_key) AS total_customers,
        SUM(sales_amount) AS total_sales,
        SUM(quantity) AS total_quantity,
        ROUND(AVG(IFNULL(sales_amount / NULLIF(quantity, 0), 0)), 1) AS avg_selling_price
    FROM
        base_query
    GROUP BY
        product_key,
        product_name,
        category,
        subcategory,
        cost
)
/* Final query combines all product results into one output */
SELECT
    product_key,
    product_name,
    category,
    subcategory,
    cost,
    last_sales_date,
    TIMESTAMPDIFF(MONTH, last_sales_date, CURDATE()) AS recency_in_month,
    CASE
        WHEN total_sales > 50000 THEN 'High-performer'
        WHEN total_sales >= 10000 THEN 'Mid-range'
        ELSE 'Low-performer'
    END AS product_segment,
    lifespan,
    total_orders,
    total_sales,
    total_quantity,
    total_customers,
    avg_selling_price,
    /* Average Order Revenue (AOR) */
    CASE
        WHEN total_orders = 0 THEN 0
        ELSE total_sales / total_orders
    END AS average_order_revenue,
    /* Average Monthly Revenue */
    CASE
        WHEN lifespan = 0 THEN total_sales
        ELSE total_sales / lifespan
    END AS avg_monthly_revenue
FROM
    product_aggregations;
