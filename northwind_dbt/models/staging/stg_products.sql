SELECT
    TRIM(productid)::INT AS product_id,
    TRIM(productname) AS product_name,
    TRIM(supplierid)::INT AS supplier_id,
    TRIM(categoryid)::INT AS category_id,
    TRIM(unit) AS unit,
    TRIM(price)::NUMERIC(10, 2) AS unit_price
FROM {{ source('bronze', 'products') }}
