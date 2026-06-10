{{ config(materialized='table') }}

select
    g.genre_name,

    count(distinct f.movie_key) as movie_count,
    countif(f.has_financial_data) as financial_movie_count,
    countif(f.clean_financial_flag) as clean_movie_count,
    countif(f.investment_outlier_flag) as investment_outlier_count,
    safe_divide(countif(f.has_financial_data), count(distinct f.movie_key)) as financial_coverage_rate,
    safe_divide(countif(f.investment_outlier_flag), count(distinct f.movie_key)) as outlier_ratio,

    avg(case when f.has_financial_data then f.budget end) as avg_budget,
    avg(case when f.has_financial_data then f.revenue end) as avg_revenue,
    avg(case when f.has_financial_data then f.profit end) as avg_profit,
    avg(case when f.has_financial_data then f.roi end) as avg_roi,

    sum(case when f.has_financial_data then f.budget end) as total_budget,
    sum(case when f.has_financial_data then f.revenue end) as total_revenue,
    sum(case when f.has_financial_data then f.profit end) as total_profit,

    safe_divide(
        sum(case when f.has_financial_data then f.profit end),
        sum(case when f.has_financial_data then f.budget end)
    ) as weighted_roi,

    safe_divide(
        sum(case when f.clean_financial_flag then f.profit end),
        sum(case when f.clean_financial_flag then f.budget end)
    ) as clean_weighted_roi,

    safe_divide(
        countif(f.financial_status = 'profitable'),
        countif(f.has_financial_data)
    ) as success_rate,

    safe_divide(
        countif(f.clean_financial_flag and f.financial_status = 'profitable'),
        countif(f.clean_financial_flag)
    ) as clean_success_rate,

    avg(f.average_rating) as avg_average_rating,
    avg(f.num_votes) as avg_num_votes,
    avg(f.popularity) as avg_popularity

from {{ ref('fact_movie_financials') }} f
join {{ ref('bridge_movie_genres') }} bg
    on f.movie_key = bg.movie_key
join {{ ref('dim_genre') }} g
    on bg.genre_key = g.genre_key

group by g.genre_name
