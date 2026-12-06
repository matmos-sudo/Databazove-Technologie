SELECT
    s.supplier_id,
    s.supplier_name,
    s.contact_name,
    s.address,
    s.postal_code,
    s.phone,
    ci.city_id
FROM {{ ref('stg_suppliers') }} s
JOIN {{ ref('dim_countries') }} co
    ON s.country = co.country_name
JOIN {{ ref('dim_cities') }} ci
    ON s.city = ci.city_name
   AND ci.country_id = co.country_id
ORDER BY s.supplier_id
