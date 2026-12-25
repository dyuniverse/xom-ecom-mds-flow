with

sales as(
	select
	product_code,
	discount_perc
	from {{ ref('slv_ecom_sales') }}
)

, product as(
	select
		product_code,
		category
	from {{ ref('slv_product') }}
)

select
	coalesce(p.category,'Unlisted') as category,
	cast(avg(s.discount_perc)*100 as decimal(10,2)) as avg_discount_perc
from sales as s
left join product as p
	on s.product_code = p.product_code
group by p.category
order by avg_discount_perc desc