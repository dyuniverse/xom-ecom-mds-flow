select
    segment,
    sum(sales) as total_sales,
    sum(profit) as total_profit
from {{ ref('slv_ecom_sales') }}
group by segment
order by total_sales desc