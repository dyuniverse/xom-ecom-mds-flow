with source as (
    select *
    from {{ ref('brz_region') }}
)

select
    region_code,
    city,
    state,
    country,
    region,
    market,
    country_latitude,
    country_longitude
from source