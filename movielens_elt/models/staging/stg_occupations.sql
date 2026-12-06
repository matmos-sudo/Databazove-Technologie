SELECT
    TRIM(id)::INT AS occupations_id,
    TRIM(name) AS occupation_name
FROM {{ source('bronze', 'occupations') }}