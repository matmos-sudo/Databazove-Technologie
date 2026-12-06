SELECT
    TO_CHAR(t.rated_time, 'HH24MISS')::INT AS time_id,
    t.rated_time,
    EXTRACT(HOUR FROM t.rated_time)::INT AS hour,
    EXTRACT(MINUTE FROM t.rated_time)::INT AS minute,
    EXTRACT(SECOND FROM t.rated_time)::INT AS second
FROM (
    SELECT DISTINCT rated_at::TIME AS rated_time
    FROM {{ ref('stg_ratings') }}
) t
ORDER BY t.rated_time