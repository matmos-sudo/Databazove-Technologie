SELECT
    employee_id,
    first_name,
    last_name,
    full_name,
    birth_date,
    photo,
    notes
FROM {{ ref('stg_employees') }}
ORDER BY employee_id
