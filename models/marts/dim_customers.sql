WITH
customers AS (
    SELECT
        customer_id,
        first_name,
        last_name
    FROM {{ ref("_stg_negozio__customers") }}
),

fct_orders AS (
    SELECT
        customer_id,
        SUM(payment_amount) AS lifetime_value
    FROM {{ ref('fct_orders') }}
    GROUP BY customer_id
),

employees AS (
    SELECT
        employee_id,
        customer_id
    FROM {{ ref('employees') }}
),

customer_orders AS (

    SELECT
        customer_id,

        MIN(order_date) AS first_order_date,
        MAX(order_date) AS most_recent_order_date,
        COUNT(order_id) AS number_of_orders

    FROM {{ ref('_stg_negozio__orders') }}

    GROUP BY customer_id

),

final AS (
    SELECT
        customers.customer_id,
        customers.first_name,
        customers.last_name,
        customer_orders.first_order_date,
        customer_orders.most_recent_order_date,
        COALESCE(customer_orders.number_of_orders, 0) AS number_of_orders,
        fct_orders.lifetime_value,
        employees.employee_id
    FROM customers
    LEFT JOIN customer_orders
        ON customers.customer_id = customer_orders.customer_id
    LEFT JOIN fct_orders
        ON customers.customer_id = fct_orders.customer_id
    LEFT JOIN employees
        ON customers.customer_id = employees.customer_id
)

SELECT
    customer_id,
    first_name,
    last_name,
    first_order_date,
    most_recent_order_date,
    lifetime_value,
    employee_id,
    number_of_orders
FROM final
