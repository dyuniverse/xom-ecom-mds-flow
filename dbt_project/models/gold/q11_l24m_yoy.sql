--sales by year_month in the last 24 months
--output:
--- year_month, sales, sply_sales, yoy
--1. Dựng bảng calendar liên tục bắt đầu từ min cho tới max order_date
--2. Tính current sales by order_date từ bảng ecom_sales
--3. Self join để lấy same period last year sales
--4. Tính yoy
with
sales as(
    select
        order_date,
        region_code,
        sales
    from  {{ ref('slv_ecom_sales') }}    
)
, bounds as( -- thiết lập min và max cho bảng calendar
select
	min(order_date) as min_date,
	max(order_date) as max_date
from sales
)
, dates as(-- dựng danh sách ngày liên tục từ min cho đến max
select
cast(unnest(generate_series(min_date, max_date, interval 1 day)) as date) as calendar_date
-- vì generate_series trả về 1 list, unnest để bung mỗi phần tử trong list từ 1 dòng
from bounds
)
, calendar as(-- tạo bảng calendar
select
	calendar_date,
	strftime(calendar_date, '%Y-%m') as year_month, -- cột để group by
	date_trunc('month', calendar_date) as start_of_month -- cột để self join
from dates
)
, sales_by_order_date as(-- tính sales cho mỗi order_date
select
	order_date,
	sum(sales) as sales
from dev_silver.slv_ecom_sales
group by order_date
)
, base as(-- tính sales cho mỗi year_month
select
	 year_month,
	 start_of_month,
	 sum(sales) as sales
from calendar as c -- join từ calendar để đảm bảo lấy full year_month
left join sales_by_order_date as s
	on c.calendar_date = s.order_date
group by c.year_month, c.start_of_month
)
, sameperiodlastyear as(-- self join để lấy sply sales
select
	cur.year_month,
	cur.sales,
	prev.sales as sply_sales
from base as cur
left join base as prev
	on prev.start_of_month = cur.start_of_month - interval 1 year
	-- điều kiện join: tháng hiện tại - 1 năm = tháng cùng kỳ năm ngoái
) 
select
	year_month,
	sales,
	sply_sales,
	cast(100*divide(sales-sply_sales, sply_sales) as decimal(10,2)) as yoy
from sameperiodlastyear
order by year_month desc
limit 24