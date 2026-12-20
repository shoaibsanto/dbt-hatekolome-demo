-- [Topic 5: Analysis] Files in analyses/ are compiled (ref() resolved) but never created in the database.
-- Run `dbt compile`, then open target/compiled/.../top_customers_by_value.sql and run it by hand.
select
    full_name,
    country_name,
    lifetime_value_usd,
    rank() over (order by lifetime_value_usd desc) as value_rank
from {{ ref('dim_customers') }}
order by value_rank
limit 3
