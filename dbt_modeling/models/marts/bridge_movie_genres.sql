select distinct
    m.movie_key,
    g.genre_key,
    sg.movie_id,
    sg.genre_id,
    sg.genre_order
from {{ ref('stg_movie_genres') }} sg
join {{ ref('dim_movie') }} m
    on sg.movie_id = m.movie_id
join {{ ref('dim_genre') }} g
    on sg.genre_id = g.genre_id
