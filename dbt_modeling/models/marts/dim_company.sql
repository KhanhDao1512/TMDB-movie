select
    farm_fingerprint(cast(company_id as string)) as company_key,
    company_id,
    any_value(company_name) as company_name
from {{ ref('stg_movie_companies') }}
where company_id is not null
group by company_id
