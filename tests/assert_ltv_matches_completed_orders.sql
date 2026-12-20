-- [Topic 6: Tests] Singular test: any SQL file in tests/. It fails if it returns rows.
-- Checks that the total lifetime value in dim_customers equals completed revenue in fct_orders.
select
    d.total_ltv,
    f.total_completed
from (select sum(lifetime_value_usd) as total_ltv from {{ ref('dim_customers') }}) d
cross join (
    select sum(amount_usd) as total_completed
    from {{ ref('fct_orders') }}
    where status = 'completed'
) f
where d.total_ltv <> f.total_completed
