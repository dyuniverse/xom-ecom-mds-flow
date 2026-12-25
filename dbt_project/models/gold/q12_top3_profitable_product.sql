--top 3 product in every category
--output: category, product_code, product_name, profit, rnk
--1. join ecom_sales và product, group by category>>product_code, sum(profit)
--2. xếp hạng với row_number() partition by category và order by profit desc, product_code asc tránh trùng hạng
--3. lọc ra các dòng có rnk <= 3
with
sales as(
select *
from {{ ref('slv_ecom_sales') }}
)
, product as(
select *
from {{ ref('slv_product') }}
)
, profit_by_product as(
select
	p.category, 
	p.product_code,
	p.product_name,
	sum(profit) as profit
from sales as s
left join product as p
	on s.product_code = p.product_code
group by p.category, p.product_code, p.product_name
)
, ranking_by_category as(
select
	category,
	product_code,
	product_name,
	profit,
	row_number() over(partition by category order by profit desc, product_code asc) as rnk
	-- thêm điều kiện product_code nếu trùng hạng profit
from profit_by_product
)
select
	category,
	product_code,
	product_name,
	profit,
	rnk
from ranking_by_category
where rnk <= 3 and category is not null
order by category asc, rnk asc