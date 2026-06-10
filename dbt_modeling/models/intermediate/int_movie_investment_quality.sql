select
    *,

    -- Financial warning: ROI can be inflated when the budget denominator is not credible.
    has_financial_data
        and budget < 10000 as tiny_budget_flag,

    has_financial_data
        and roi > 50 as extreme_roi_flag,

    -- Audience warning: high rating with weak vote evidence.
    average_rating >= 7.5
        and num_votes < 100 as low_vote_high_rating_flag,

    (
        has_financial_data
        and (budget < 10000 or roi > 50)
    ) as financial_outlier_flag,

    (
        average_rating >= 7.5
        and num_votes < 100
    ) as rating_outlier_flag,

    (
        (
            has_financial_data
            and (budget < 10000 or roi > 50)
        )
        or (
            average_rating >= 7.5
            and num_votes < 100
        )
    ) as investment_outlier_flag,

    (
        has_financial_data
        and not (budget < 10000 or roi > 50)
    ) as clean_financial_flag,

    case
        when has_financial_data and budget < 10000 and roi > 50
            then 'tiny_budget_and_extreme_roi'
        when has_financial_data and budget < 10000
            then 'tiny_budget'
        when has_financial_data and roi > 50
            then 'extreme_roi'
        when average_rating >= 7.5 and num_votes < 100
            then 'low_vote_high_rating'
        else 'normal'
    end as investment_quality_reason

from {{ ref('int_movie_financials') }}
