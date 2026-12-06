SELECT
    p.product_id,
    p.product_name,
    c.category_id,
    s.supplier_id,
    p.unit,
    p.unit_price
FROM {{ ref('stg_products') }} p
JOIN {{ ref('dim_categories') }} c
    ON p.category_id = c.category_id
JOIN {{ ref('dim_suppliers') }} s
    ON p.supplier_id = s.supplier_id
ORDER BY p.product_id
