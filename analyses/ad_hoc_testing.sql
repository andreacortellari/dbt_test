SELECT customer_id
FROM {{ ref('_stg_negozio__customers') }}
GROUP BY customer_id
HAVING COUNT(*) > 1
