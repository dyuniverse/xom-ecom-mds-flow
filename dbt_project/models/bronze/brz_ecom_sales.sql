select
    trim(cast(row_id as varchar)) as row_id,
    trim(cast(order_id as varchar)) as order_id,
    cast(order_date as date) as order_date,
    trim(cast(customer_id as varchar)) as customer_id,
    trim(cast(segment as varchar)) as segment,
    trim(cast(region_code as varchar)) as region_code,
    trim(cast(product_code as varchar)) as product_code,
    cast(quantity as integer) as quantity,
    cast(sales as decimal(10, 2)) as sales,
    cast(discount as decimal(10, 2)) as discount_perc,
    cast(profit as decimal(10, 2)) as profit
from {{ source('raw', 'ecom_sales') }}