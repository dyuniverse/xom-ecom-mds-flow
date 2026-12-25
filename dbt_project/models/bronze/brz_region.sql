select
    trim(cast(region_code as varchar)) as region_code,
    trim(cast(city as varchar)) as city,
    trim(cast(state as varchar)) as state,
    trim(cast(country as varchar)) as country,
    cast(country_latitude as decimal(10, 6)) as country_latitude,
    cast(country_longitude as decimal(10, 6)) as country_longitude,
    trim(cast(region as varchar)) as region,
    trim(cast(market as varchar)) as market
from {{ source('raw', 'region') }}