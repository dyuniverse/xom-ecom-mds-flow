--% customers buying from multiple regions
--output:
--- customer_id,
--- full_name,
--- first_region,
--- first_city,
--- first_country,
--- other_region_order_count,
--- multi_region_pct_overall
--1. lấy danh sách distinct customer_id, order_date, order_id, region_code
--2. tìm first_region_code, gắn cờ is_not_first_region, is_multi_region_customer
--3. other_region_order_count = sum(is_not_first_region), % = multi_region_customer / total_customers
--4. gắn % vào customer_region as multi_region_pct_overall

with 
sales as(
    select *
    from {{ ref('slv_ecom_sales') }}
)
, customer as(
    select *
    from {{ ref('slv_customer') }}
)
, region as(
    select *
    from {{ ref('slv_region') }}
)
, base as(-- danh sách order của từng customers gồm thông tin order_date và region
select distinct
	customer_id,
	order_date,
	order_id,
	region_code,
	sum(sales) as sales
from sales
group by 	
	customer_id,
	order_date,
	order_id,
	region_code
)
, is_not_first_region_flagged as(-- tìm first_region mỗi khách hàng, gắn cờ các order có region khác first region
select
	*,
	first_value(region_code) over(partition by customer_id order by order_date asc, order_id asc) as first_region,
	case 
		when region_code <> first_value(region_code) over(partition by customer_id order by order_date asc, order_id asc)
		then 1 else 0 
    end as is_not_first_region -- nếu order có region <> first_region thì gắn cờ is_not_first_region
from base
)
, multi_region_customer_flagged as(--gắn cờ khách hàng có order từ nhiều region
select
	customer_id,
	first_region,
	sum(sales) as sales,
	sum(is_not_first_region ) as other_region_order_count, -- số order có region khác first region
	case when sum(is_not_first_region) > 0 then 1 else 0 end as is_multi_region_customer
    -- nếu khách hàng có ít nhất 1 order đến từ region <> first region thì được tính là multi region customer
from is_not_first_region_flagged 
group by customer_id, first_region
)
, calc_multi_region_pct as(-- tính tỷ lệ khách hàng mua nhiều region / tổng khách hàng
select
	count(customer_id) as total_customers,
	sum(is_multi_region_customer) as multi_region_customers,
	cast(100*sum(is_multi_region_customer)/count(customer_id) as decimal(10,2)) as multi_region_pct
from multi_region_customer_flagged
)
select
	mrc.customer_id,
	c.full_name,
	mrc.first_region,
	r.city as first_city,
	mrc.other_region_order_count,
	r.country as first_country,
	mrc.sales,
	(select multi_region_pct from calc_multi_region_pct) as multi_region_pct_overall -- gắn số overall toàn bảng
from multi_region_customer_flagged as mrc
left join customer as c
	on mrc.customer_id = c.customer_id
left join region as r
	on mrc.first_region = r.region_code
where mrc.is_multi_region_customer = 1 -- chỉ lấy những khách hàng mua nhiều region
order by sales desc
limit 20