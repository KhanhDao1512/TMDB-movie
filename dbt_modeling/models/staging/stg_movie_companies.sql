select distinct
    cast(movie_id as string) as movie_id,
    cast(company_id as string) as company_id,
    nullif(trim(company_name), '') as company_name,
    safe_cast(company_order as int64) as company_order,
    nullif(trim(company_role), '') as company_role
from {{ source('movie_raw', 'raw_movie_companies') }}
where movie_id is not null
  and company_id is not null
