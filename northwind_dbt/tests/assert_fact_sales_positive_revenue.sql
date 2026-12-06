SELECT
    order_detail_id,
    quantity,
    unit_price,
    total_price
FROM {{ ref('fact_sales') }}
WHERE quantity <= 0
   OR unit_price < 0
   OR total_price <> (quantity * unit_price)::NUMERIC(12, 2)
