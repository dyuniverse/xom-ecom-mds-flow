select
    row_id,
    order_id,
    discount_perc
from {{ ref('brz_ecom_sales') }}
where discount_perc < 0
   or discount_perc >= 1