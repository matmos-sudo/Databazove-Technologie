SELECT
    TO_CHAR(d.order_date, 'YYYYMMDD')::INT AS date_id,
    d.order_date,
    EXTRACT(DAY FROM d.order_date)::INT AS day,
    EXTRACT(MONTH FROM d.order_date)::INT AS month,
    EXTRACT(YEAR FROM d.order_date)::INT AS year,
    TO_CHAR(d.order_date, 'YYYY-MM') AS year_month,
    EXTRACT(ISODOW FROM d.order_date)::INT AS day_of_week,
    TO_CHAR(d.order_date, 'FMDay') AS day_name,
    EXTRACT(WEEK FROM d.order_date)::INT AS week,
    TO_CHAR(d.order_date, 'FMMonth') AS month_name,
    EXTRACT(QUARTER FROM d.order_date)::INT AS quarter
FROM (
    SELECT DISTINCT order_date
    FROM {{ ref('stg_orders') }}
) d
ORDER BY d.order_date
