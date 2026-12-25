with

sales as (
    select
        order_id,
        region_code,
        sales,
        profit
    from {{ ref('slv_ecom_sales') }}
),

regions as (
    select
        region_code,
        market
    from {{ ref('slv_region') }}
)

select
    r.market,
    count(distinct s.order_id) as order_count,
    sum(s.sales) as total_sales,
    sum(s.profit) as total_profit,
    cast(
        coalesce(sum(s.profit) / nullif(sum(s.sales), 0), 0) * 100
        as decimal(10, 2)
    ) as profit_margin
from sales as s
inner join regions as r
    on s.region_code = r.region_code
group by r.market
having order_count >= 100
order by profit_margin desc