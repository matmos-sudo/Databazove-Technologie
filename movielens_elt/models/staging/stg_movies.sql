SELECT
    TRIM(id)::INT AS movie_id,
    TRIM(title) AS movie_title,
    TRIM(release_year) AS release_year
FROM {{ source('bronze', 'movies') }}