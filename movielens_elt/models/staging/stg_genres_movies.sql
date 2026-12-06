SELECT
    TRIM(id)::INT AS genre_movies_id,
    TRIM(movie_id)::INT AS movie_id,
    TRIM(genre_id)::INT AS genre_id
FROM {{ source('bronze', 'genres_movies') }}