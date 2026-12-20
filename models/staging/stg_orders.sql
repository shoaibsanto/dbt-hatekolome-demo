-- [Topic 2: Models] Staging model for raw.orders
select
    order_id,
    customer_id,
    order_date,
    lower(status) as status,
    amount_usd
from {{ source('raw', 'orders') }}
