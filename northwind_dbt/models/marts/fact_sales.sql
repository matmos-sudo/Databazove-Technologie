SELECT
    od.order_detail_id,
    o.order_id,
    c.customer_id,
    e.employee_id,
    p.product_id,
    s.shipper_id,
    d.date_id,
    od.quantity,
    p.unit_price,
    (od.quantity * p.unit_price)::NUMERIC(12, 2) AS total_price,
    1 AS item_count
FROM {{ ref('stg_orderdetails') }} od
JOIN {{ ref('stg_orders') }} o
    ON od.order_id = o.order_id
JOIN {{ ref('dim_customers') }} c
    ON o.customer_id = c.customer_id
JOIN {{ ref('dim_employees') }} e
    ON o.employee_id = e.employee_id
JOIN {{ ref('dim_products') }} p
    ON od.product_id = p.product_id
JOIN {{ ref('dim_shippers') }} s
    ON o.shipper_id = s.shipper_id
JOIN {{ ref('dim_date') }} d
    ON o.order_date = d.order_date
ORDER BY od.order_detail_id
