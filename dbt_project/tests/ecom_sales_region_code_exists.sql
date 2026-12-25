{{ config(severity = 'warn') }}

select distinct
    s.region_code
from {{ ref('brz_ecom_sales') }} as s
left join {{ ref('brz_region') }} as r
    on s.region_code = r.region_code
where s.region_code is not null
  and r.region_code is null