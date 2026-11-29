{{
    config(
        materialized='incremental',
        unique_key='order_id'
    )
}}

WITH
payments AS (
    SELECT
        order_id,
        SUM(payment_amount) AS payment_amount
    FROM {{ ref('_stg_stripe__payments') }}
    WHERE payment_status = 'success'
    GROUP BY order_id
),

final AS (
    SELECT
        orders.order_id,
        orders.order_date,
        orders.customer_id,
        payments.payment_amount
    FROM {{ ref('_stg_negozio__orders') }} AS orders
    LEFT JOIN payments
        ON orders.order_id = payments.order_id
    ORDER BY orders.order_id
)

SELECT
    order_id,
    order_date,
    customer_id,
    payment_amount
FROM final
{% if is_incremental() %}
    WHERE final.order_date > (
        SELECT DATE_SUB(MAX(existing_orders.order_date), INTERVAL 1 DAY)
        FROM {{ this }} AS existing_orders
    )
{% endif %}
