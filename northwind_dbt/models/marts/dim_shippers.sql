SELECT
    shipper_id,
    shipper_name,
    phone
FROM {{ ref('stg_shippers') }}
ORDER BY shipper_id
