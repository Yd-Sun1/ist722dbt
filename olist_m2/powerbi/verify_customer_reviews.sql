-- Run each statement separately in a Snowflake worksheet after dbt build.
-- This is the plain-SQL counterpart of analyses/verify_customer_reviews.sql.
-- It reads data only and is fixed to OLIST_M2.DBT_YSUN217_M2_OLIST.
-- Use your own existing role with read access and select warehouse COMPUTE_WH.
-- The raw baseline and no-item check also require read access to the referenced RAW tables.
-- A mart-only dashboard role can run the other checks and use saved source-validation results.
-- Confirm the output location; no credentials are included in this project.
select current_database(), current_schema(), current_role(), current_warehouse();

-- Raw source totals use a different whitespace check from the staging view.
select
    count(*) as review_records,
    count(distinct review_id) as distinct_review_identifiers,
    count(distinct order_id) as reviewed_orders,
    sum(try_cast(review_score as integer)) as score_sum,
    avg(try_cast(review_score as integer)) as average_review_score,
    count_if(try_cast(review_score as integer) >= 4) as positive_reviews,
    count_if(coalesce(regexp_replace(review_comment_message, '^[[:space:]]*$', ''), '') <> '') as commented_reviews,
    sum(datediff(day, cast(try_cast(review_creation_date as timestamp) as date),
                      cast(try_cast(review_answer_timestamp as timestamp) as date))) as calendar_days_sum
from OLIST_M2.RAW.ORDER_REVIEWS;

-- Expected: 99,224 records; 98,410 distinct review IDs; 98,673 reviewed orders;
-- score sum 405,471; positive reviews 76,470; comments 40,950; calendar-days sum 256,223.
-- Reconcile the dashboard measures before applying any status or date filters.
select
    count(*) as fact_rows,
    sum(review_count) as review_records,
    count(distinct review_id) as distinct_review_identifiers,
    count(distinct order_id) as reviewed_orders,
    sum(review_score) as score_sum,
    avg(review_score) as average_review_score,
    count_if(positive_review_flag) as positive_reviews,
    count_if(positive_review_flag) / nullif(sum(review_count), 0) as positive_review_rate,
    count_if(has_comment_flag) as commented_reviews,
    sum(days_to_answer) as calendar_days_sum,
    avg(days_to_answer) as average_days_to_answer
from OLIST_M2.DBT_YSUN217_M2_OLIST.FACT_REVIEWS;

-- This returns no rows when the composite grain is unique.
select review_id, order_id, count(*) as rows_per_pair
from OLIST_M2.DBT_YSUN217_M2_OLIST.FACT_REVIEWS
group by 1, 2
having count(*) > 1;

-- Check missing members explicitly, in addition to relationships tests.
select count_if(
    customer_key = '-1' or customer_geography_key = '-1' or order_status_key = '-1'
    or review_creation_date_key < 0 or review_answer_date_key < 0 or purchase_date_key < 0
) as records_on_unknown_member
from OLIST_M2.DBT_YSUN217_M2_OLIST.FACT_REVIEWS;

-- Match the score distribution visual.
select review_score, sum(review_count) as review_records
from OLIST_M2.DBT_YSUN217_M2_OLIST.FACT_REVIEWS
group by 1
order by 1;

-- Match the answer-month trend. Sum these counts, not these averages, for a total.
select d.year_month, sum(f.review_count) as review_records,
       avg(f.review_score) as average_review_score
from OLIST_M2.DBT_YSUN217_M2_OLIST.FACT_REVIEWS f
join OLIST_M2.DBT_YSUN217_M2_OLIST.DIM_DATE d on d.date_key = f.review_answer_date_key
group by 1
order by 1;

-- Match the historical customer-state visual.
select g.state, sum(f.review_count) as review_records,
       avg(f.review_score) as average_review_score
from OLIST_M2.DBT_YSUN217_M2_OLIST.FACT_REVIEWS f
join OLIST_M2.DBT_YSUN217_M2_OLIST.DIM_GEOGRAPHY g on g.geography_key = f.customer_geography_key
group by 1
order by 1;

-- Preserve reviewed orders with no order-item rows: expected 759 review records.
select count(*) as review_records_for_orders_without_items
from OLIST_M2.DBT_YSUN217_M2_OLIST.FACT_REVIEWS f
where not exists (
    select 1 from OLIST_M2.RAW.ORDER_ITEMS i
    where trim(i.order_id) = f.order_id
);

-- Match the status slicer, with all source statuses retained.
select s.order_status_code, sum(f.review_count) as review_records,
       avg(f.review_score) as average_review_score
from OLIST_M2.DBT_YSUN217_M2_OLIST.FACT_REVIEWS f
join OLIST_M2.DBT_YSUN217_M2_OLIST.DIM_ORDER_STATUS s
    on s.order_status_key = f.order_status_key
group by 1
order by 1;

-- The Power BI date-table source must have one continuous Calendar row per date.
select min(full_date) as first_calendar_date, max(full_date) as last_calendar_date,
       count(*) as calendar_rows, count(distinct full_date) as distinct_calendar_dates,
       datediff(day, min(full_date), max(full_date)) + 1 as expected_calendar_rows
from OLIST_M2.DBT_YSUN217_M2_OLIST.DIM_DATE
where date_member_type = 'Calendar';
