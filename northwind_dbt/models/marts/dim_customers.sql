SELECT
    c.customer_id,
    c.customer_name,
    c.contact_name,
    c.address,
    c.postal_code,
    ci.city_id
FROM {{ ref('stg_customers') }} c
JOIN {{ ref('dim_countries') }} co
    ON c.country = co.country_name
JOIN {{ ref('dim_cities') }} ci
    ON c.city = ci.city_name
   AND ci.country_id = co.country_id
ORDER BY c.customer_id
