SELECT
    f.order_detail_id,
    f.order_id,
    d.order_date,
    d.year,
    d.quarter,
    d.month,
    d.month_name,
    d.year_month,
    c.customer_id,
    c.customer_name,
    c_city.city_name AS customer_city,
    c_country.country_name AS customer_country,
    e.employee_id,
    e.full_name AS employee_name,
    sh.shipper_id,
    sh.shipper_name,
    p.product_id,
    p.product_name,
    cat.category_id,
    cat.category_name,
    sup.supplier_id,
    sup.supplier_name,
    s_city.city_name AS supplier_city,
    s_country.country_name AS supplier_country,
    f.quantity,
    f.unit_price,
    f.total_price,
    f.item_count
FROM {{ ref('fact_sales') }} f
JOIN {{ ref('dim_date') }} d
    ON f.date_id = d.date_id
JOIN {{ ref('dim_customers') }} c
    ON f.customer_id = c.customer_id
JOIN {{ ref('dim_cities') }} c_city
    ON c.city_id = c_city.city_id
JOIN {{ ref('dim_countries') }} c_country
    ON c_city.country_id = c_country.country_id
JOIN {{ ref('dim_employees') }} e
    ON f.employee_id = e.employee_id
JOIN {{ ref('dim_shippers') }} sh
    ON f.shipper_id = sh.shipper_id
JOIN {{ ref('dim_products') }} p
    ON f.product_id = p.product_id
JOIN {{ ref('dim_categories') }} cat
    ON p.category_id = cat.category_id
JOIN {{ ref('dim_suppliers') }} sup
    ON p.supplier_id = sup.supplier_id
JOIN {{ ref('dim_cities') }} s_city
    ON sup.city_id = s_city.city_id
JOIN {{ ref('dim_countries') }} s_country
    ON s_city.country_id = s_country.country_id
