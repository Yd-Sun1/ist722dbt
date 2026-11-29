-- Preserve every source pair and its rating and comment flag, including orders without items.
with source_reviews as (
    select
        trim(review_id) as review_id,
        trim(order_id) as order_id,
        try_cast(review_score as integer) as review_score,
        coalesce(regexp_replace(review_comment_message, '^[[:space:]]*$', ''), '') <> '' as has_comment_flag,
        try_cast(review_creation_date as timestamp) as review_creation_at,
        try_cast(review_answer_timestamp as timestamp) as review_answered_at
    from {{ source('olist', 'ORDER_REVIEWS') }}
)
select coalesce(r.review_id, f.review_id) as review_id,
       coalesce(r.order_id, f.order_id) as order_id
from source_reviews r
full outer join {{ ref('fact_reviews') }} f
    on f.review_id = r.review_id and f.order_id = r.order_id
where r.review_id is null
   or f.review_id is null
   or f.review_score <> r.review_score
   or f.has_comment_flag <> r.has_comment_flag
   or f.positive_review_flag <> (r.review_score >= 4)
   or f.review_creation_date_key <> {{ date_key('r.review_creation_at') }}
   or f.review_answer_date_key <> {{ date_key('r.review_answered_at') }}
   or f.days_to_answer is null
   or f.days_to_answer <> {{ dbt.datediff('cast(r.review_creation_at as date)',
                                        'cast(r.review_answered_at as date)', 'day') }}
