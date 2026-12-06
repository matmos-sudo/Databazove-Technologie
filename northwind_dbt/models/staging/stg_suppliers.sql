SELECT
    TRIM(supplierid)::INT AS supplier_id,
    TRIM(suppliername) AS supplier_name,
    TRIM(contactname) AS contact_name,
    TRIM(address) AS address,
    CASE
        WHEN TRIM(city) = 'Londona' THEN 'London'
        ELSE TRIM(city)
    END AS city,
    NULLIF(TRIM(postalcode), '') AS postal_code,
    TRIM(country) AS country,
    TRIM(phone) AS phone
FROM {{ source('bronze', 'suppliers') }}
