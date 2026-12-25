select
    row_id,
    order_id,
    order_date
from {{ ref('brz_ecom_sales') }}
where order_date > current_date