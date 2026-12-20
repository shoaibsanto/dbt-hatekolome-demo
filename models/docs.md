{# [Topic 7: Doc blocks] Long descriptions written once in Markdown, reused with doc('name').
   They appear in the site made by `dbt docs generate` + `dbt docs serve`. #}

{% docs __overview__ %}
# dbt Hatekolome Demo

A small project on Neon Postgres that shows the core dbt ideas: sources, seeds, models,
tests, docs, Jinja, macros, packages, materializations and a production target.

Flow: `raw.customers` / `raw.orders` -> staging views -> marts (`dim_customers`, `fct_orders`).
{% enddocs %}

{% docs order_status %}
Current state of an order.

| Value | Meaning |
|---|---|
| `completed` | Paid and delivered |
| `returned` | Customer sent it back |
| `pending` | Placed but not finished yet |
{% enddocs %}

{% docs lifetime_value_usd %}
Sum of `amount_usd` over a customer's **completed** orders only. Returned and pending orders are not counted.
{% enddocs %}
