WITH all_countries AS (
    SELECT DISTINCT country AS country_name
    FROM {{ ref('stg_customers') }}
    WHERE country IS NOT NULL

    UNION

    SELECT DISTINCT country AS country_name
    FROM {{ ref('stg_suppliers') }}
    WHERE country IS NOT NULL
)

SELECT
    ROW_NUMBER() OVER (ORDER BY country_name)::INT AS country_id,
    country_name
FROM all_countries
ORDER BY country_id
