WITH country_totals AS (
    SELECT
        co.country_id,
        co.country_name,
        COUNT(DISTINCT c.customer_id)::INT AS active_customers,
        COUNT(DISTINCT f.order_id)::INT AS order_count,
        SUM(f.quantity)::INT AS total_quantity,
        SUM(f.total_price)::NUMERIC(12, 2) AS total_revenue
    FROM {{ ref('fact_sales') }} f
    JOIN {{ ref('dim_customers') }} c
        ON f.customer_id = c.customer_id
    JOIN {{ ref('dim_cities') }} ci
        ON c.city_id = ci.city_id
    JOIN {{ ref('dim_countries') }} co
        ON ci.country_id = co.country_id
    GROUP BY
        co.country_id,
        co.country_name
)

SELECT
    country_id,
    country_name,
    active_customers,
    order_count,
    total_quantity,
    total_revenue,
    ROUND(
        total_revenue / NULLIF(order_count, 0),
        2
    ) AS avg_order_value,
    ROUND(
        (total_revenue / SUM(total_revenue) OVER ()) * 100,
        2
    ) AS revenue_share_pct
FROM country_totals
ORDER BY total_revenue DESC
