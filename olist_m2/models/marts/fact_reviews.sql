-- Grain: one review_id and order_id pair. Reviews are recorded at order level.
select
    cast(r.review_id as varchar(32))                                      as review_id,
    cast(r.order_id as varchar(32))                                       as order_id,
    cast(coalesce(d_creation.date_key, -1) as integer)                     as review_creation_date_key,
    cast(coalesce(d_answer.date_key, -1) as integer)                       as review_answer_date_key,
    cast(coalesce(d_purchase.date_key, -1) as integer)                     as purchase_date_key,
    cast(coalesce(c.customer_key, {{ unknown_key() }}) as varchar(32))     as customer_key,
    cast(coalesce(g.geography_key, {{ unknown_key() }}) as varchar(32))    as customer_geography_key,
    cast(coalesce(s.order_status_key, {{ unknown_key() }}) as varchar(32)) as order_status_key,
    cast(r.review_score as integer)                                       as review_score,
    cast(1 as integer)                                                    as review_count,
    cast(r.review_score >= 4 as boolean)                                  as positive_review_flag,
    cast(r.review_comment_message is not null as boolean)                 as has_comment_flag,
    cast({{ dbt.datediff('cast(r.review_creation_at as date)',
                         'cast(r.review_answered_at as date)', 'day') }}
         as integer)                                                      as days_to_answer
from {{ ref('stg_order_reviews') }} r
left join {{ ref('stg_orders') }} o
    on o.order_id = r.order_id
left join {{ ref('stg_customers') }} sc
    on sc.customer_id = o.customer_id
left join {{ ref('dim_customer') }} c
    on c.customer_unique_id = sc.customer_unique_id
left join {{ ref('dim_geography') }} g
    on g.zip_code_prefix = sc.zip_code_prefix
left join {{ ref('dim_order_status') }} s
    on s.order_status_code = o.order_status
left join {{ ref('dim_date') }} d_creation
    on d_creation.date_key = {{ date_key('r.review_creation_at') }}
left join {{ ref('dim_date') }} d_answer
    on d_answer.date_key = {{ date_key('r.review_answered_at') }}
left join {{ ref('dim_date') }} d_purchase
    on d_purchase.date_key = {{ date_key('o.purchase_at') }}
