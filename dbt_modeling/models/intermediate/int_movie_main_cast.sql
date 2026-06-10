select
    movie_id,
    person_id,
    person_name,
    character_name,
    cast_order
from {{ ref('stg_movie_cast') }}
where cast_order between 0 and 4