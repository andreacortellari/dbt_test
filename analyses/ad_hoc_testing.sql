select customer_id
from {{ ref('_stg_negozio__customers') }}
group by customer_id
having COUNT(*) > 1
