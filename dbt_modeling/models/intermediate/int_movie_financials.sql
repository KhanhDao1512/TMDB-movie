select
    movie_id,
    release_year_date,
    release_year,
    runtime,

    budget,
    revenue,

    case
        when budget is not null and revenue is not null
        then revenue - budget
    end as profit,

    case
        when budget is not null and revenue is not null
        then safe_divide(revenue - budget, budget)
    end as roi,

    case
        when budget is not null and revenue is not null
        then safe_divide(revenue, budget)
    end as revenue_to_budget_ratio,

    case
        when budget is not null and revenue is not null then true
        else false
    end as has_financial_data,

    case
        when budget is null then 'unknown'
        when budget < 10000000 then 'low_budget'
        when budget < 50000000 then 'mid_budget'
        when budget < 150000000 then 'high_budget'
        else 'blockbuster_budget'
    end as budget_bucket,

    case
        when budget is null or revenue is null then 'unknown'
        when revenue - budget > 0 then 'profitable'
        when revenue - budget = 0 then 'break_even'
        else 'loss'
    end as financial_status,

    average_rating,
    num_votes,
    log_votes,
    popularity

from {{ ref('stg_movies') }}
