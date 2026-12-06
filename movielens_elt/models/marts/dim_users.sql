SELECT
    u.user_id,
    u.gender,
    u.zip_code,
    a.age_group_name,
    o.occupation_name
FROM {{ ref('stg_users') }} u
LEFT JOIN {{ ref('stg_age_group') }} a
    ON u.age = a.age_group_id
LEFT JOIN {{ ref('stg_occupations') }} o
    ON u.occupation_id = o.occupations_id