with

customers as (select * from {{ ref("_stg_negozio__customers") }}),

fct_orders as (
    select
        customer_id,
        SUM(payment_amount) as lifetime_value
    from {{ ref('fct_orders') }}
    group by 1
),

employees as (
    select * from {{ ref('employees') }}
),

customer_orders as (

    select
        customer_id,

        MIN(order_date) as first_order_date,
        MAX(order_date) as most_recent_order_date,
        COUNT(order_id) as number_of_orders

    from {{ ref('_stg_negozio__orders') }}

    group by 1

),

final as (

    select
        customers.customer_id,
        customers.first_name,
        customers.last_name,
        customer_orders.first_order_date,
        customer_orders.most_recent_order_date,
        fct_orders.lifetime_value,
        employee_id,
        COALESCE(customer_orders.number_of_orders, 0) as number_of_orders

    from customers
    left join
        customer_orders
        on customers.customer_id = customer_orders.customer_id
    left join fct_orders using (customer_id)
    left join employees using (customer_id)
)

select *
from final
