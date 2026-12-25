with source as(
    select *
    from {{ ref('brz_customer') }}
)

select
    customer_id,
    first_name,
    last_name,
    concat_ws(' ', first_name, last_name) as full_name,
    birth_date,
    date_diff('year', birth_date, current_date()) as age,
    case 
        when marital_status = 'M' then 'Married'
        when marital_status = 'S' then 'Single'
        else 'Unknown'
    end as marital_status,
    case
        when gender = 'M' then 'Male'
        when gender = 'F' then 'Female'
        else 'Unknown'
    end as gender,
    email_address,
    annual_income,
    occupation,
    case
        when home_owner = 'Y' then 'Yes'
        else 'No'
    end as home_owner
from source