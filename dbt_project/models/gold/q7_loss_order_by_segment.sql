with
sales as(
    select
		order_id,
		segment,
		profit
    from {{ ref('slv_ecom_sales') }}
)

, total_orders as( -- calc total order by segment
select
	segment,
	count(distinct order_id) as order_count
from sales
group by segment
)
, loss_orders as( -- calc total loss order and loss amount by segment
select
	segment,
	count(distinct order_id) as loss_order_count,
	sum(profit) as lost_amount
from sales
where profit < 0
group by segment
)
select
	t.segment,
	loss_order_count,
	lost_amount,
	cast(100*coalesce(loss_order_count/order_count,0) as decimal(10,2)) as loss_order_rate
    -- calc loss order rate = loss orders / total orders
from total_orders as t
left join loss_orders as l
	on t.segment = l.segment
order by loss_order_rate desc