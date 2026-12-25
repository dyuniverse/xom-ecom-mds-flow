select
    trim(cast(product_code as varchar)) as product_code,
    trim(cast(product as varchar)) as product_name,
    trim(cast(category as varchar)) as category,
    trim(cast(subcategory as varchar)) as sub_category
from {{ source('raw', 'product') }}