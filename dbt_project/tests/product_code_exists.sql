{{ config(severity = 'warn') }}
-- Find customer ids having sales but not existing in customer table
select distinct
    s.product_code
from {{ ref('brz_ecom_sales') }} as s
left join {{ ref('brz_product') }} as p
    on s.product_code = p.product_code
where s.product_code is not null
  and p.product_code is null