SELECT
    u.age_group_name,
    COUNT(*) AS rating_count,
    ROUND(AVG(r.rating), 2) AS avg_rating,
    COUNT(DISTINCT r.user_id) AS active_users
FROM {{ ref('fact_rating') }} r
JOIN {{ ref('dim_users') }} u ON u.user_id = r.user_id
GROUP BY u.age_group_name
ORDER BY CASE u.age_group_name
    WHEN 'Under 18' THEN 1
    WHEN '18-24' THEN 2
    WHEN '25-34' THEN 3
    WHEN '35-44' THEN 4
    WHEN '45-49' THEN 5
    WHEN '50-55' THEN 6
    WHEN '56+' THEN 7
    ELSE 8
END