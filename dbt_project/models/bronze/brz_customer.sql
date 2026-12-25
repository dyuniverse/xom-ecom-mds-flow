select
    trim(cast(customer_id as varchar)) as customer_id,
    trim(cast(first_name as varchar)) as first_name,
    trim(cast(last_name as varchar)) as last_name,
    cast(birth_date as date) as birth_date,
    trim(cast(marital_status as varchar)) as marital_status,
    trim(cast(gender as varchar)) as gender,
    trim(cast(email_address as varchar)) as email_address,
    cast(annual_income as bigint) as annual_income,
    trim(cast(education_level as varchar)) as education_level,
    trim(cast(occupation as varchar)) as occupation,
    trim(cast(home_owner as varchar)) as home_owner
from {{ source('raw', 'customer') }}