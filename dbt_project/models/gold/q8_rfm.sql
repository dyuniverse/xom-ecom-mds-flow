with 
sales as(
    select
        order_id,
        customer_id,
        sales,
        discount_perc,
        order_date
    from {{ ref('slv_ecom_sales') }}
)
, customer as(
    select
        customer_id,
        full_name
    from {{ ref('slv_customer') }}
)
, customer_rfm as(
select
	customer_id,
	sum(sales*(1-discount_perc)) as monetary,
	count(distinct order_id) as frequency,
	max(order_date) as last_purchase_date,
	date_diff('day', max(order_date), date'2023-12-31') as recency -- supposing current_date = 2023-12-31
from sales
group by customer_id
)
, scored as(
select
	crfm.customer_id,
	c.full_name,
	recency,
	monetary,
	frequency,
	ntile(5) over(order by recency asc) as r_score,
	ntile(5) over(order by frequency desc) as f_score,
	ntile(5) over(order by monetary desc) as m_score
from customer_rfm as crfm
left join customer as c
	on crfm.customer_id = c.customer_id
)
select
	*,
	concat(r_score, f_score, m_score) as rfm_score
from scored
order by monetary desc