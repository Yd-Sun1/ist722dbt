-- Check the actual order's customer, location, status and purchase date.
select f.review_id, f.order_id
from {{ ref('fact_reviews') }} f
left join {{ ref('stg_orders') }} o on o.order_id = f.order_id
left join {{ ref('stg_customers') }} sc on sc.customer_id = o.customer_id
left join {{ ref('dim_customer') }} c on c.customer_unique_id = sc.customer_unique_id
left join {{ ref('dim_geography') }} g on g.zip_code_prefix = sc.zip_code_prefix
left join {{ ref('dim_order_status') }} s on s.order_status_code = o.order_status
left join {{ ref('dim_date') }} d on d.date_key = {{ date_key('o.purchase_at') }}
where f.customer_key <> coalesce(c.customer_key, {{ unknown_key() }})
   or f.customer_geography_key <> coalesce(g.geography_key, {{ unknown_key() }})
   or f.order_status_key <> coalesce(s.order_status_key, {{ unknown_key() }})
   or f.purchase_date_key <> coalesce(d.date_key, -1)
