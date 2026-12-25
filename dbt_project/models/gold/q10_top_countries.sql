with
sales as(
    select
        customer_id,
        region_code,
        sales
    from  {{ ref('slv_ecom_sales') }}    
)
, region as(
    select *
    from {{ ref('slv_region') }}
)
select
	r.country,
	count(distinct s.region_code) as active_regions, -- active regions are regions with sales
	count(distinct s.customer_id) as active_customers, -- active customers are customers with sales
	sum(sales) as total_sales
from sales as s
inner join region as r
	on s.region_code = r.region_code
group by r.country
order by total_sales desc
limit 15