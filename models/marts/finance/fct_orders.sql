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
    GROUP BY 1
),

final AS (
    SELECT
        order_id,
        order_date,
        customer_id,
        payment_amount
    FROM {{ ref('_stg_negozio__orders') }}
    LEFT JOIN payments USING (order_id)
    ORDER BY order_id
)

SELECT *
FROM final
{% if is_incremental() %}
    WHERE
        order_date
        > (SELECT DATE_SUB(MAX(order_date), INTERVAL 1 DAY) FROM {{ this }})
{% endif %}
