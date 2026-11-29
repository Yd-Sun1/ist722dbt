select
    trim(review_id)                                        as review_id,
    trim(order_id)                                         as order_id,
    try_cast(review_score as integer)                      as review_score,
    nullif(trim(review_comment_message,
                ' ' || chr(9) || chr(10) || chr(13)), '')   as review_comment_message,
    try_cast(review_creation_date as timestamp)            as review_creation_at,
    try_cast(review_answer_timestamp as timestamp)         as review_answered_at
from {{ source('olist', 'ORDER_REVIEWS') }}
