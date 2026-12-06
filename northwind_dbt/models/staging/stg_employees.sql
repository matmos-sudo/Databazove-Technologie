SELECT
    TRIM(employeeid)::INT AS employee_id,
    TRIM(lastname) AS last_name,
    TRIM(firstname) AS first_name,
    TRIM(firstname) || ' ' || TRIM(lastname) AS full_name,
    TRIM(birthdate)::TIMESTAMP::DATE AS birth_date,
    NULLIF(TRIM(photo), '') AS photo,
    NULLIF(TRIM(notes), '') AS notes
FROM {{ source('bronze', 'employees') }}
