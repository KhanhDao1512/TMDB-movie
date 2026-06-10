select distinct
    cast(movie_id as string) as movie_id,
    cast(person_id as string) as person_id,
    nullif(trim(person_name), '') as person_name,
    nullif(trim(known_for_department), '') as known_for_department,
    nullif(trim(`character`), '') as character_name,
    safe_cast(cast_order as int64) as cast_order
from {{ source('movie_raw', 'raw_movie_cast') }}
where movie_id is not null
  and person_id is not null
