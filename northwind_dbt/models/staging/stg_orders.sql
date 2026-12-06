SELECT
    TRIM(orderid)::INT AS order_id,
    TRIM(customerid)::INT AS customer_id,
    TRIM(employeeid)::INT AS employee_id,
    TRIM(orderdate)::TIMESTAMP::DATE AS order_date,
    TRIM(shipperid)::INT AS shipper_id
FROM {{ source('bronze', 'orders') }}
