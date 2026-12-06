SELECT
    TRIM(orderdetailid)::INT AS order_detail_id,
    TRIM(orderid)::INT AS order_id,
    TRIM(productid)::INT AS product_id,
    TRIM(quantity)::INT AS quantity
FROM {{ source('bronze', 'orderdetails') }}
