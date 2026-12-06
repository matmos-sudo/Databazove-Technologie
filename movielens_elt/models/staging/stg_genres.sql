SELECT
    TRIM(id)::INT AS genres_id,
    TRIM(name) AS genres_name
FROM {{ source('bronze', 'genres') }}