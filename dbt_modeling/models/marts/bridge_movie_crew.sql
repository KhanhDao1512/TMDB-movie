select distinct
    m.movie_key,
    p.person_key,
    c.movie_id,
    c.person_id,
    c.department,
    c.job
from {{ ref('stg_movie_crew') }} c
join {{ ref('dim_movie') }} m
    on c.movie_id = m.movie_id
join {{ ref('dim_person') }} p
    on c.person_id = p.person_id