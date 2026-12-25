with source as(
    select *
    from {{ ref('brz_ecom_sales') }}
)
select
    *,
    sales / nullif(quantity,0) as unit_price,
    sales * discount_perc as discount_amount,
    profit / nullif(sales,0) as profit_margin
from source