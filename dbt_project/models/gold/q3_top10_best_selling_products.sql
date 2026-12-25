with
sales as (
    select
        product_code,
        quantity
    from {{ ref('slv_ecom_sales') }}
),
product as (
    select
        product_code,
        product_name
    from {{ ref('slv_product') }}
),
select
	s.product_code,
	p.product_name,
	sum(s.quantity) as total_quantity
from sales as s
join product as p
	on s.product_code = p.product_code 
group by s.product_code, p.product_name
order by total_quantity desc, s.product_code asc
limit 10