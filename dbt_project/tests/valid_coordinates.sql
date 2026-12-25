select
    country_longitude,
    country_latitude
from {{ ref('brz_region') }}
where (country_longitude > 180 or country_longitude < -180)
or (country_latitude > 90 or country_latitude < -90)