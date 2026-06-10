select distinct
    m.movie_key,
    c.company_key,
    sc.movie_id,
    sc.company_id,
    sc.company_order,
    sc.company_role
from {{ ref('stg_movie_companies') }} sc
join {{ ref('dim_movie') }} m
    on sc.movie_id = m.movie_id
join {{ ref('dim_company') }} c
    on sc.company_id = c.company_id
