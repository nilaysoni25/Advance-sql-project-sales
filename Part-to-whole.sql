WITH category_sales as (SELECT category,sum(sales_amount) as total_sales

from gold_fact f left join gold_product p on p.product_key = f.product_key

group by category)

SELECT
  category,
  total_sales,
  sum(total_sales) over () overall_sales,
  concat(
    round(
      (
        cast(total_sales as FLOAT) / sum(total_sales) over ()
      ) * 100,
      2
    ),
    '%')
   as percentage_of_total
from
  category_sales
order by
  total_sales DESC;

