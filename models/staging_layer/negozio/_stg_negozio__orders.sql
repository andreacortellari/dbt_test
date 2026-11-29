SELECT
    id AS order_id,
    user_id AS customer_id,
    order_date,
    status
FROM {{ source('negozio', 'orders') }}
ORDER BY order_id
