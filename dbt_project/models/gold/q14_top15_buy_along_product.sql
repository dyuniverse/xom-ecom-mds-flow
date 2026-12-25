--top 15 product pairs which are most frequently bought together
--output: product_A, product_B, co_occurrence
--1. lấy ra danh sách distinct order_id, product với điều kiện order phải có ít nhất 2 sản phẩm và product_code is not null
--2. self join với điều kiện on s1.order_id = s2.order_id and s1.producr_code < s2.product_code
--3. Đếm số order_id như là co_occurrence 

with 
sales as(
select distinct
	order_id,
	product_code
from {{ref('slv_ecom_sales')}}
)
, order_product as(-- đếm số lượng sản phẩm trên mỗi đơn hàng
select
	order_id,
	product_code,
	count(distinct product_code) over(partition by order_id) as product_count
from sales
where product_code is not null
)
, base as(-- chỉ lấy những đơn hàng có ít nhất 2 sp trở lên
select
	order_id,
	product_code
from order_product
where product_count >= 2
)
select
	b1.product_code as product_A,
	b2.product_code as product_B,
	count(distinct b1.order_id) as co_occurrence
from base as b1
inner join base as b2 -- inner join để chỉ lấy những cặp product thỏa điều kiện
	on b1.order_id = b2.order_id -- cùng chung một order
	and b1.product_code < b2.product_code -- dùng < để map đúng theo thứ tự, không dùng <> sẽ bị dup kiểu (A,B) và (B,A)
group by b1.product_code, b2.product_code
order by co_occurrence desc, product_A asc, product_B asc
limit 15

-- Ví dụ order_1 có 3 sp A, B, C
-- Ghép cặp theo cấu trúc (A,B); (B,C); (A,C)
-- - tránh được case (B,A); (C, B); (C, A) do dùng "<" thay vì "<>"
-- - tránh được (A, null) do dùng inner join thay cho left join