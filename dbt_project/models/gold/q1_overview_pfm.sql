select
    sum(sales) as total_cumulative_sales,
    sum(profit) as total_cumulative_profit
from {{ ref('slv_ecom_sales') }}