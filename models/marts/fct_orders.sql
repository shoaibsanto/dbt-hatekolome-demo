-- [Topic 11: Materializations] incremental: first run builds the table,
-- later runs only insert/update new rows instead of rebuilding everything.
{{
    config(
        materialized='incremental',
        unique_key='order_id'
    )
}}

select
    order_id,
    customer_id,
    order_date,
    status,
    amount_usd
from {{ ref('stg_orders') }}

{% if is_incremental() %}
  -- Only runs after the table exists: pick rows newer than what we already have.
  where order_date >= (select max(order_date) from {{ this }})
{% endif %}
