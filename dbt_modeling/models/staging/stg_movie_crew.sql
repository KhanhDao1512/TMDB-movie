select distinct
    cast(movie_id as string) as movie_id,
    cast(person_id as string) as person_id,
    nullif(trim(person_name), '') as person_name,
    nullif(trim(department), '') as department,
    nullif(trim(job), '') as job
from {{ source('movie_raw', 'raw_movie_crew') }}
where movie_id is not null
  and person_id is not null
