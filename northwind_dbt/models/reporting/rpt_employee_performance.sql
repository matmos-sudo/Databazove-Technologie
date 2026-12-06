SELECT
    e.employee_id,
    e.full_name AS employee_name,
    COUNT(DISTINCT f.order_id)::INT AS order_count,
    COUNT(DISTINCT f.customer_id)::INT AS unique_customers,
    COALESCE(SUM(f.quantity), 0)::INT AS total_quantity,
    COALESCE(SUM(f.total_price), 0)::NUMERIC(12, 2) AS total_revenue,
    COALESCE(
        ROUND(SUM(f.total_price) / NULLIF(COUNT(DISTINCT f.order_id), 0), 2),
        0
    )::NUMERIC(10, 2) AS avg_order_value
FROM {{ ref('dim_employees') }} e
LEFT JOIN {{ ref('fact_sales') }} f
    ON e.employee_id = f.employee_id
GROUP BY
    e.employee_id,
    e.full_name
ORDER BY
    total_revenue DESC,
    e.employee_id
