select
    cast(movie_id as string) as movie_id,
    safe_cast(tmdb_id as int64) as tmdb_id,

    nullif(trim(title), '') as title,
    nullif(trim(overview), '') as overview,

    safe_cast(release_year as int64) as release_year,
    case
        when safe_cast(release_year as int64) between 1800 and 2200
        then date(safe_cast(release_year as int64), 1, 1)
    end as release_year_date,
    safe_cast(runtime as int64) as runtime,
    nullif(trim(original_language), '') as original_language,

    nullif(safe_cast(budget as int64), 0) as budget,
    nullif(safe_cast(revenue as int64), 0) as revenue,

    safe_cast(average_rating as float64) as average_rating,
    safe_cast(num_votes as int64) as num_votes,
    case
        when safe_cast(num_votes as int64) is not null
         and safe_cast(num_votes as int64) >= 0
        then log10(safe_cast(num_votes as float64) + 1)
    end as log_votes,
    safe_cast(popularity as float64) as popularity

from {{ source('movie_raw', 'raw_movies') }}
where movie_id is not null
