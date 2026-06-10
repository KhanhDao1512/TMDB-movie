select distinct
    farm_fingerprint(cast(person_id as string)) as person_key,
    person_id,
    person_name
from (
    select person_id, person_name from {{ ref('stg_movie_cast') }}
    union distinct
    select person_id, person_name from {{ ref('stg_movie_crew') }}
)
where person_id is not null