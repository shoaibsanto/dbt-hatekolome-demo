-- [Topic 2: Models] A model is one SELECT in a .sql file. dbt wraps it in CREATE VIEW/TABLE.
-- Staging = light cleanup of one source table, nothing more.
select
    customer_id,
    full_name,
    {{ clean_email('email') }} as email,   -- [Topic 9: Macros] reusable SQL snippet
    upper(country_code)        as country_code,
    signup_date
from {{ source('raw', 'customers') }}      -- [Topic 3: Sources]
