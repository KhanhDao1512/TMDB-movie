select distinct
    movie_id,
    person_id,
    person_name
from {{ ref('stg_movie_crew') }}
where job = 'Director'