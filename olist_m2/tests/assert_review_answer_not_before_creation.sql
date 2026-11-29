select review_id, order_id
from {{ ref('stg_order_reviews') }}
where review_answered_at < review_creation_at
