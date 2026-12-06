WITH category_totals AS (
    SELECT
        cat.category_id,
        cat.category_name,
        COUNT(DISTINCT p.product_id)::INT AS sold_products,
        COUNT(DISTINCT f.order_id)::INT AS order_count,
        SUM(f.quantity)::INT AS total_quantity,
        SUM(f.total_price)::NUMERIC(12, 2) AS total_revenue
    FROM {{ ref('fact_sales') }} f
    JOIN {{ ref('dim_products') }} p
        ON f.product_id = p.product_id
    JOIN {{ ref('dim_categories') }} cat
        ON p.category_id = cat.category_id
    GROUP BY
        cat.category_id,
        cat.category_name
)

SELECT
    category_id,
    category_name,
    sold_products,
    order_count,
    total_quantity,
    total_revenue,
    ROUND(
        (total_revenue / SUM(total_revenue) OVER ()) * 100,
        2
    ) AS revenue_share_pct
FROM category_totals
ORDER BY total_revenue DESC
