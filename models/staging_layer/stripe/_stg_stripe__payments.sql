SELECT
    id AS payment_id,
    orderid AS order_id,
    paymentmethod AS payment_method,
    status AS payment_status,
    amount / 100 AS payment_amount,
    created AS payment_created,
    _batched_at
FROM {{ source('stripe', 'payment') }}
ORDER BY order_id
