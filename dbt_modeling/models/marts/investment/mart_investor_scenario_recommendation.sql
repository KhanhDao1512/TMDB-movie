{{ config(materialized='table') }}

with movie_scenarios as (

    select
        f.movie_key,
        f.budget_bucket,
        g.genre_name,
        p.person_name as director_name,
        coalesce(c.company_name, 'unknown_company') as company_name,

        f.has_financial_data,
        f.clean_financial_flag,
        f.investment_outlier_flag,
        f.budget,
        f.profit,
        f.roi,
        f.financial_status,
        f.average_rating,
        f.num_votes

    from {{ ref('fact_movie_financials') }} f
    join {{ ref('bridge_movie_genres') }} bg
        on f.movie_key = bg.movie_key
    join {{ ref('dim_genre') }} g
        on bg.genre_key = g.genre_key
    join {{ ref('bridge_movie_crew') }} bcr
        on f.movie_key = bcr.movie_key
    join {{ ref('dim_person') }} p
        on bcr.person_key = p.person_key
    left join {{ ref('bridge_movie_company') }} bco
        on f.movie_key = bco.movie_key
        and bco.company_role = 'main_production_company'
    left join {{ ref('dim_company') }} c
        on bco.company_key = c.company_key

    where bcr.job = 'Director'
      and f.has_financial_data

)

select
    budget_bucket,
    genre_name,
    director_name,
    company_name,

    count(distinct movie_key) as movie_count,
    countif(clean_financial_flag) as clean_movie_count,
    countif(investment_outlier_flag) as investment_outlier_count,
    safe_divide(countif(investment_outlier_flag), count(distinct movie_key)) as outlier_ratio,

    safe_divide(
        sum(profit),
        sum(budget)
    ) as weighted_roi,

    safe_divide(
        sum(case when clean_financial_flag then profit end),
        sum(case when clean_financial_flag then budget end)
    ) as clean_weighted_roi,

    safe_divide(
        countif(clean_financial_flag and financial_status = 'profitable'),
        countif(clean_financial_flag)
    ) as clean_success_rate,

    sum(case when clean_financial_flag then profit end) as clean_total_profit,
    avg(average_rating) as avg_average_rating,
    avg(num_votes) as avg_num_votes

from movie_scenarios

group by
    budget_bucket,
    genre_name,
    director_name,
    company_name

having clean_movie_count >= 1
