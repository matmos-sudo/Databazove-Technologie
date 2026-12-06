SELECT
    TRIM(customerid)::INT AS customer_id,
    REPLACE(TRIM(customername), '''''', '''') AS customer_name,
    REPLACE(TRIM(contactname), '''''', '''') AS contact_name,
    REPLACE(TRIM(address), '''''', '''') AS address,
    TRIM(city) AS city,
    NULLIF(TRIM(postalcode), '') AS postal_code,
    TRIM(country) AS country
FROM {{ source('bronze', 'customers') }}
