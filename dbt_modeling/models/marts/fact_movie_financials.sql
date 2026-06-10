{{ config(
    materialized='table',
    partition_by={
      "field": "release_year_date",
      "data_type": "date",
      "granularity": "year"
    },
    cluster_by=["budget_bucket", "financial_status", "release_year"]
) }}

select
    m.movie_key,
    f.movie_id,

    f.release_year_date,
    f.release_year,

    f.budget,
    f.revenue,
    f.profit,
    f.roi,
    f.revenue_to_budget_ratio,

    f.has_financial_data,
    f.budget_bucket,
    f.financial_status,

    f.runtime,
    f.average_rating,
    f.num_votes,
    f.log_votes,
    f.popularity,

    f.tiny_budget_flag,
    f.extreme_roi_flag,
    f.low_vote_high_rating_flag,
    f.financial_outlier_flag,
    f.rating_outlier_flag,
    f.investment_outlier_flag,
    f.clean_financial_flag,
    f.investment_quality_reason

from {{ ref('int_movie_investment_quality') }} f
join {{ ref('dim_movie') }} m
    on f.movie_id = m.movie_id
