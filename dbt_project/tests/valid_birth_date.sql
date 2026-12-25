select
    customer_id,
    birth_date
from {{ ref('brz_customer') }}
where birth_date < date '1900-01-01'
   or birth_date > current_date