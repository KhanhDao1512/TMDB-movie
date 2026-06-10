# dbt Modeling Layer

This dbt project transforms normalized TMDb raw tables in BigQuery into a movie financial star schema and investment marts for Power BI.

## Layer Design

```text
BigQuery raw sources
    ↓
staging models
    ↓
intermediate models
    ↓
fact / dimension / bridge models
    ↓
investment marts
    ↓
Power BI dashboard
```

## Important Models

### Staging

- `stg_movies`
- `stg_movie_genres`
- `stg_movie_companies`
- `stg_movie_crew`
- `stg_movie_cast`

### Intermediate

- `int_movie_financials`: calculates profit, ROI, budget bucket, and financial status.
- `int_movie_investment_quality`: creates outlier and clean-financial flags.
- `int_movie_directors`
- `int_movie_main_cast`

### Star Schema

- `fact_movie_financials`
- `dim_movie`
- `dim_genre`
- `dim_company`
- `dim_person`
- `bridge_movie_genres`
- `bridge_movie_company`
- `bridge_movie_crew`
- `bridge_movie_cast`

### Investment Marts

- `mart_budget_strategy`
- `mart_genre_investment_performance`
- `mart_director_investment_performance`
- `mart_company_investment_performance`
- `mart_investor_scenario_recommendation`

## Investment Quality Rules

`int_movie_investment_quality` creates three explainable warning rules:

| Flag | Rule | Purpose |
|---|---|---|
| `tiny_budget_flag` | `budget < 10000` | catches ROI inflated by a very small denominator |
| `extreme_roi_flag` | `roi > 50` | catches unusually high return records |
| `low_vote_high_rating_flag` | `average_rating >= 7.5 and num_votes < 100` | catches high ratings with weak vote evidence |

The downstream marts use these flags to calculate clean metrics such as clean weighted ROI, clean success rate, clean movie count, and outlier ratio.

## Run Commands

Run the full dbt project:

```bash
dbt run
```

Run the investment-quality pipeline and marts:

```bash
dbt run --select int_movie_investment_quality+ mart_budget_strategy mart_genre_investment_performance mart_director_investment_performance mart_company_investment_performance mart_investor_scenario_recommendation
```

Compile without executing:

```bash
dbt compile
```

## Source Configuration

Raw source tables are configured in:

```text
models/staging/source.yml
```

Update the `database` and `schema` fields if you run this project under another BigQuery project or dataset.

