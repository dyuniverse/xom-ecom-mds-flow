select
    row_id,
    order_id,
    quantity,
    sales
from {{ ref('brz_ecom_sales') }}
where quantity < 0 or sales < 0