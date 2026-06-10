select distinct
    cast(movie_id as string) as movie_id,
    cast(genre_id as string) as genre_id,
    nullif(trim(genre_name), '') as genre_name,
    safe_cast(genre_order as int64) as genre_order
from {{ source('movie_raw', 'raw_movie_genres') }}
where movie_id is not null
  and genre_id is not null
