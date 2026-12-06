SELECT
    TRIM(categoryid)::INT AS category_id,
    TRIM(categoryname) AS category_name,
    NULLIF(TRIM(description), '') AS description
FROM {{ source('bronze', 'categories') }}
