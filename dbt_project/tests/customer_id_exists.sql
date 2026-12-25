{{ config(severity = 'warn') }}
-- Find customer ids having sales but not existing in customer table
select distinct
    s.customer_id
from {{ ref('brz_ecom_sales') }} as s
left join {{ ref('brz_customer') }} as c
    on s.customer_id = c.customer_id
where s.customer_id is not null
  and c.customer_id is null