# dbt Hatekolome Demo

A small, readable dbt project on **Neon Postgres** that covers 12 core dbt topics with real working code. The data is tiny on purpose (5 customers, 8 orders) so every model, test and macro can be understood by reading it.

Each file carries a comment tagged `[Topic N]` that explains the idea right where it is used.

## What it builds

```
raw.customers ─┐                          ┌─> dim_customers (table)
               ├─> staging views ─────────┤
raw.orders ────┘   stg_customers          └─> fct_orders    (incremental)
                   stg_orders
seed: country_codes ─────────────────────────> joined into dim_customers
```

Two layers only: **staging** (light cleanup of each raw table) and **marts** (the tables people query).

| Object | Type | What it holds |
|---|---|---|
| `stg_customers` | view | cleaned customers (lower-cased email, upper-cased country code) |
| `stg_orders` | view | cleaned orders |
| `dim_customers` | table | one row per customer: country name, order counts per status, lifetime value |
| `fct_orders` | incremental | one row per order |
| `country_codes` | seed | BD / DE / US to country name |

## The 12 topics and where to find them

| # | Topic | Where |
|---|---|---|
| 1 | Intro | `dbt_project.yml`, `profiles.yml` |
| 2 | Models | `models/staging/*.sql`, `models/marts/*.sql` |
| 3 | Sources | `models/staging/_sources.yml` |
| 4 | Seeds | `seeds/country_codes.csv`, `seeds/_seeds.yml` |
| 5 | Analysis | `analyses/top_customers_by_value.sql` |
| 6 | Tests | `models/marts/_marts.yml`, `tests/assert_ltv_matches_completed_orders.sql`, `macros/test_positive_value.sql` |
| 7 | Doc blocks | `models/docs.md` |
| 8 | Jinja | `models/marts/dim_customers.sql` (loop over `var('order_statuses')`) |
| 9 | Macros | `macros/clean_email.sql`, `macros/test_positive_value.sql` |
| 10 | Packages | `packages.yml` (`dbt_utils`) |
| 11 | Materializations | view (staging), table (`dim_customers`), incremental (`fct_orders`) |
| 12 | Production deploy | `profiles.yml` (dev and prod targets), `.github/workflows/dbt_prod.yml` |

### Short notes per topic

1. **Intro.** `dbt_project.yml` names the project and sets folder paths and defaults. `profiles.yml` says which database to connect to.
2. **Models.** A model is one `SELECT` in a `.sql` file. dbt wraps it in `CREATE VIEW` or `CREATE TABLE`.
3. **Sources.** Raw tables dbt did not build are declared once, then read with `source('raw', 'orders')`. They show up in lineage and can be tested.
4. **Seeds.** Small static CSV files loaded as tables with `dbt seed`. Used here for the country lookup.
5. **Analysis.** SQL in `analyses/` is compiled but never created in the database. Good for one-off queries that still use `ref()`.
6. **Tests.** Generic tests (`unique`, `not_null`, `accepted_values`, `relationships`), a custom generic test (`positive_value`), a `dbt_utils` test, and one singular test. A test passes when its query returns zero rows. 20 tests in total.
7. **Doc blocks.** Long descriptions written once in `models/docs.md` and reused with `doc('name')`. They appear in the docs site.
8. **Jinja.** A `{% for %}` loop turns the list `["completed", "returned", "pending"]` into one count column per status.
9. **Macros.** `clean_email()` is reusable SQL. `positive_value` is a macro that becomes a test.
10. **Packages.** `dbt_utils` is installed with `dbt deps`.
11. **Materializations.** View, table and incremental. `fct_orders` only processes new rows after the first run (`is_incremental()` with `unique_key='order_id'`).
12. **Production deploy.** Two targets, `dev` (schema `dbt_dev`) and `prod` (schema `dbt_prod`), with credentials from environment variables. A GitHub Actions workflow runs `dbt build --target prod`.

## Run it yourself

You need Python 3.9+, `git`, and a Postgres database (this project was built on [Neon](https://neon.tech)).

**1. Install dbt**

```bash
python -m venv .venv
# Windows: .venv\Scripts\activate      macOS/Linux: source .venv/bin/activate
pip install dbt-postgres
```

**2. Create the raw tables.** Run `raw_data.sql` once in your database (for Neon, use the SQL Editor). It creates `raw.customers` and `raw.orders` with sample rows.

**3. Set the connection details as environment variables.** Use the direct host, without `-pooler`.

PowerShell:

```powershell
$env:NEON_HOST = "<your-neon-host>"
$env:NEON_USER = "<your-user>"
$env:NEON_PASSWORD = "<your-password>"
```

bash:

```bash
export NEON_HOST=<your-neon-host>
export NEON_USER=<your-user>
export NEON_PASSWORD=<your-password>
```

`NEON_DB` is optional and defaults to `neondb`. No password is stored in this repository.

**4. Install packages and build**

```bash
dbt deps
dbt build              # dev target: seed + run + test, in dependency order
dbt build --target prod
```

**5. Look at the docs site**

```bash
dbt docs generate
dbt docs serve
```

## `compile` vs `run` vs `build`

| Command | What it does |
|---|---|
| `dbt compile` | Turns Jinja into plain SQL in `target/compiled/`. Creates nothing in the database. |
| `dbt run` | Compiles and creates the models. Does not load seeds and does not run tests. |
| `dbt build` | Seeds, models and tests together in DAG order. If a test fails, models that depend on it are skipped. |

## Checked results

On a clean database, `dbt build` gives **25 of 25 passing** (1 seed, 2 views, 1 table, 1 incremental model, 20 tests). A second run of the incremental model also passes. `dbt docs generate` works. The expected result in `dim_customers`:

| customer | country | lifetime value (USD) |
|---|---|---|
| Rahim Uddin | Bangladesh | 200.50 |
| Karim Hasan | Bangladesh | 75.00 |
| Anna Schmidt | Germany | 200.00 |
| John Smith | United States | 60.25 |
| Sara Khan | Bangladesh | 150.00 |

Lifetime value counts completed orders only, so the total (685.75) equals completed revenue in `fct_orders`. The singular test `assert_ltv_matches_completed_orders` checks exactly this.

## Project layout

```
.
├── analyses/top_customers_by_value.sql
├── macros/{clean_email.sql, test_positive_value.sql}
├── models/
│   ├── docs.md
│   ├── staging/{_sources.yml, stg_customers.sql, stg_orders.sql}
│   └── marts/{_marts.yml, dim_customers.sql, fct_orders.sql}
├── seeds/{country_codes.csv, _seeds.yml}
├── tests/assert_ltv_matches_completed_orders.sql
├── .github/workflows/dbt_prod.yml
├── dbt_project.yml
├── packages.yml
├── profiles.yml
└── raw_data.sql
```

## Production deploy with GitHub Actions

`.github/workflows/dbt_prod.yml` runs `dbt deps`, `dbt build --target prod` and `dbt docs generate`. It starts on a manual trigger or a push to `main`. Add three repository secrets first: `NEON_HOST`, `NEON_USER`, `NEON_PASSWORD`.

## Author

Shoaib Santo, [shoaibsanto.com](https://shoaibsanto.com)
