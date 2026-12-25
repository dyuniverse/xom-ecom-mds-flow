with source as (
    select *
    from {{ ref('brz_product') }}
)

select
    product_code,
    product_name,
    category,
    array_to_string( -- gộp các thành phần trong list về 1 chuỗi duy nhất
        list_transform( -- nhận list, áp dụng lambda, trả về list mới
            string_split(lower(sub_category), ' '), -- đưa subcate về lower, split chuỗi theo dấu cách, trả về list các từ đơn
            lambda w: upper(left(w, 1)) || substring(w, 2) -- tách từ đơn thành 2 phần, chữ cái đầu viết hoa sau đó ghép với phần còn lại của text
        ),
        ' '
    ) as sub_category
from source