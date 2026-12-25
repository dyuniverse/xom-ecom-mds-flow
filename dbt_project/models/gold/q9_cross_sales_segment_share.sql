with 
sales as(
    select
		product_code,
		sales,
		segment
	from {{ ref('slv_ecom_sales') }}
)
, product as(
	select *   
	from {{ ref('slv_product') }}
)
,sales_breakdown as(
select
	coalesce(p.category, 'Unlisted') as category,
	sum(
	case
		when segment = 'Consumer' then sales
	end
	) as consumer_sales,
	sum(
	case
		when segment = 'Corporate' then sales
	end
	) as corporate_sales,
		sum(
	case
		when segment = 'Self-Employed' then sales
	end
	) as self_emp_sales,
	sum(sales) as total_sales
from sales as s
left join product as p
	on s.product_code = p.product_code
group by p.category
)
select
	category,
	cast(100*divide(coalesce(consumer_sales,0), total_sales) as decimal(10,2)) as consumer_share,
	cast(100*divide(coalesce(corporate_sales,0), total_sales) as decimal(10,2)) as corporare_share,
	cast(100*divide(coalesce(self_emp_sales,0), total_sales) as decimal(10,2)) as corporare_share,
from sales_breakdown