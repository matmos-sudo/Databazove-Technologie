WITH all_cities AS (
    SELECT DISTINCT
        city AS city_name,
        country AS country_name
    FROM {{ ref('stg_customers') }}
    WHERE city IS NOT NULL

    UNION

    SELECT DISTINCT
        city AS city_name,
        country AS country_name
    FROM {{ ref('stg_suppliers') }}
    WHERE city IS NOT NULL
)

SELECT
    ROW_NUMBER() OVER (ORDER BY co.country_id, c.city_name)::INT AS city_id,
    c.city_name,
    co.country_id
FROM all_cities c
JOIN {{ ref('dim_countries') }} co
    ON c.country_name = co.country_name
ORDER BY city_id
