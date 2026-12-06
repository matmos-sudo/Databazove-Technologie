SELECT
    d.year_month,
    d.year,
    d.month,
    d.month_name,
    COUNT(DISTINCT f.order_id)::INT AS order_count,
    SUM(f.quantity)::INT AS total_quantity,
    SUM(f.total_price)::NUMERIC(12, 2) AS total_revenue,
    ROUND(
        SUM(f.total_price) / NULLIF(COUNT(DISTINCT f.order_id), 0),
        2
    ) AS avg_order_value
FROM {{ ref('fact_sales') }} f
JOIN {{ ref('dim_date') }} d
    ON f.date_id = d.date_id
GROUP BY
    d.year_month,
    d.year,
    d.month,
    d.month_name
ORDER BY
    d.year,
    d.month
