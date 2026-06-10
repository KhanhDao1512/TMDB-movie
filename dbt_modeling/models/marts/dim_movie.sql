select
    farm_fingerprint(movie_id) as movie_key,
    movie_id,
    tmdb_id,
    title,
    overview,
    release_year_date,
    release_year,
    runtime,
    original_language
from {{ ref('stg_movies') }}
