{{ config(materialized='table') }}

select
    budget_bucket,

    count(distinct movie_key) as movie_count,
    countif(has_financial_data) as financial_movie_count,
    countif(clean_financial_flag) as clean_movie_count,
    countif(investment_outlier_flag) as investment_outlier_count,
    safe_divide(countif(has_financial_data), count(distinct movie_key)) as financial_coverage_rate,
    safe_divide(countif(investment_outlier_flag), count(distinct movie_key)) as outlier_ratio,

    avg(case when has_financial_data then budget end) as avg_budget,
    avg(case when has_financial_data then revenue end) as avg_revenue,
    avg(case when has_financial_data then profit end) as avg_profit,
    avg(case when has_financial_data then roi end) as avg_roi,

    sum(case when has_financial_data then budget end) as total_budget,
    sum(case when has_financial_data then revenue end) as total_revenue,
    sum(case when has_financial_data then profit end) as total_profit,

    safe_divide(
        sum(case when has_financial_data then profit end),
        sum(case when has_financial_data then budget end)
    ) as weighted_roi,

    safe_divide(
        sum(case when clean_financial_flag then profit end),
        sum(case when clean_financial_flag then budget end)
    ) as clean_weighted_roi,

    safe_divide(
        countif(financial_status = 'profitable'),
        countif(has_financial_data)
    ) as success_rate,

    safe_divide(
        countif(clean_financial_flag and financial_status = 'profitable'),
        countif(clean_financial_flag)
    ) as clean_success_rate,

    safe_divide(
        countif(financial_status = 'loss'),
        countif(has_financial_data)
    ) as loss_rate,

    avg(average_rating) as avg_average_rating,
    avg(num_votes) as avg_num_votes,
    avg(popularity) as avg_popularity

from {{ ref('fact_movie_financials') }}

group by budget_bucket
