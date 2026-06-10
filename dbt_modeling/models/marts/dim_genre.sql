select distinct
    farm_fingerprint(cast(genre_id as string)) as genre_key,
    genre_id,
    genre_name
from {{ ref('stg_movie_genres') }}