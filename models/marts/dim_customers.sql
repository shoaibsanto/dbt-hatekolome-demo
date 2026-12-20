-- [Topic 11: Materializations] table: built once per run, fast to query.
{{ config(materialized='table') }}

-- [Topic 8: Jinja] Loop over a list from dbt_project.yml (vars) to generate one column per status.
{% set statuses = var('order_statuses') %}

-- Two layers only: staging (clean copies of raw) and marts (this file).
-- ref() builds the dependency graph: dbt runs stg_customers, stg_orders and the seed first.
with order_totals as (

    select
        customer_id,
        count(*) as total_orders,
        sum(case when status = 'completed' then amount_usd else 0 end) as lifetime_value_usd,
        {% for s in statuses %}
        count(*) filter (where status = '{{ s }}') as {{ s }}_orders{{ "," if not loop.last }}
        {% endfor %}
    from {{ ref('stg_orders') }}
    group by customer_id

)

select
    c.customer_id,
    c.full_name,
    c.email,
    c.country_code,
    k.country_name,                        -- from the seed [Topic 4]
    c.signup_date,
    coalesce(t.total_orders, 0)        as total_orders,
    coalesce(t.lifetime_value_usd, 0)  as lifetime_value_usd,
    coalesce(t.completed_orders, 0)    as completed_orders,
    coalesce(t.returned_orders, 0)     as returned_orders,
    coalesce(t.pending_orders, 0)      as pending_orders
from {{ ref('stg_customers') }} c
left join order_totals t using (customer_id)
left join {{ ref('country_codes') }} k using (country_code)
