SELECT
    m.movie_id,
    m.movie_title,
    m.release_year::INT,
    COALESCE(STRING_AGG(g.genres_name, ', ' ORDER BY g.genres_name), 'Unknown') AS genres
FROM {{ ref('stg_movies') }} m
LEFT JOIN {{ ref('stg_genres_movies') }} gm
    ON m.movie_id = gm.movie_id
LEFT JOIN {{ ref('stg_genres') }} g
    ON gm.genre_id = g.genres_id
GROUP BY m.movie_id, m.movie_title, m.release_year