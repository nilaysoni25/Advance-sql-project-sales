WITH customer_spending as(
  SELECT
    c.customer_key,
    sum(f.sales_amount) AS total_spending,
    MIN(order_date) AS first_order,
    MAX(order_date) AS last_order,
    TIMESTAMPDIFF(month, MIN(order_date), Max(order_date)) as lifespan
  FROM
    gold_fact f
    LEFT JOIN gold_costumer c ON f.customer_key = c.customer_key
  GROUP BY
    c.customer_key
)


SELECT 
customer_segment,
count(customer_key) as total_customer
from (
SELECT
  customer_key,
  case
    when lifespan >= 12
    and total_spending > 5000 then 'VIP'
    when lifespan >= 12
    and total_spending <= 5000 then 'Regular'
    Else 'New'
  end customer_segment
  
from
  customer_spending ) t 
  GROUP by customer_segment
  order by  total_customer DESC;
  
  
  
  
  
  
  
  
  