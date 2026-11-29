# Customer Reviews

This business process examines the ratings recorded for Olist orders: the score
distribution, average score, share of 4–5 ratings, and differences by customer
location, order status and answer date.

`fact_reviews` is a transaction fact with one row per `review_id` and `order_id`
pair. Both identifiers are degenerate dimensions and together form the primary
key. There is no separate fact surrogate key. The supplied source contains no
duplicate pairs, so every record is retained. Duplicate pairs in a later load
fail a test rather than being silently discarded.

The four conformed dimensions are `dim_customer`, `dim_geography`,
`dim_order_status` and `dim_date`. They are shared with Order Item Sales. Customer
geography uses the customer address recorded on the reviewed order, while the
customer dimension retains the latest address. Order status is the value in the
source extract, not a reconstructed status at the time of the review.

| Fact column | Definition |
|---|---|
| review_id, order_id | Composite business key |
| review_creation_date_key | Date the survey was created or sent |
| review_answer_date_key | Date the customer answered; default review trend date |
| purchase_date_key | Purchase date of the reviewed order |
| customer_key | Customer identified by customer_unique_id |
| customer_geography_key | Customer address on that order |
| order_status_key | Order status in the source extract |
| review_score | Rating from 1 to 5; aggregate with an average |
| review_count | Always 1; sum counts order-review records |
| positive_review_flag | True for a rating of 4 or 5 |
| has_comment_flag | True when the comment message contains non-whitespace text |
| days_to_answer | Calendar-day difference between survey creation and answer |

The staging view parses the score and timestamps and treats messages containing
only spaces, tabs or line breaks as empty. It does not remove review records.
The fact starts from this view and uses left joins to the order and dimensions.
It never joins through order items: some reviewed orders have no item records.
Missing dimension matches use the existing unknown members and are counted by
the validation queries.

The model keeps all source order statuses. There is no automatic delivered-only
filter on reviews. A reviewed order can have several review records; a review
identifier can also appear on different orders. Review Count, Reviewed Orders
and distinct review identifiers therefore measure different things.

An order review cannot be assigned to one product or seller when the order has
multiple items. The model does not add these foreign keys and must not be joined
directly to `fact_order_items` in Power BI. It also does not infer review response
rate from observed review records alone.

## Run and check

Use the existing `olist_m2` dbt project and Snowflake connection. The raw source
is `OLIST_M2.RAW`. With development schema `dbt_ysun217_m2`, the existing custom
schema setting produces `OLIST_M2.DBT_YSUN217_M2_OLIST`.

For this addition, the existing shared dimensions and staging dependencies must
already be present. Run:

```sh
dbt build --select stg_order_reviews fact_reviews
```

For a fresh output schema, build the full project so that seeds and shared
dimensions are created first:

```sh
dbt build
```

Tests check the composite grain, required values, scores, source order links,
six dimension/date foreign keys, source-to-fact preservation, dimension mapping
and answer timestamps. `analyses/verify_customer_reviews.sql` contains independent
warehouse totals and grouped queries for the Power BI handoff. The run log and
handoff validation record distinguish executed checks from setup instructions.

## Power BI handoff

Use the Snowflake connector in Import mode. The `powerbi` folder contains the
query definitions, measures and relationship instructions for Windows Desktop.
All six relationships are one-to-many with a single filter direction from the
dimension to the fact. The three date roles use separate references to the same
shared calendar; keep only `date_member_type = 'Calendar'` in those queries and
mark `full_date` as the date column.

Use Review Answer Date for submitted-rating trends. Use Review Creation Date
for survey creation and Purchase Date for purchase cohorts. Apply only the date
roles needed for a page and label its date filter. Score averages and positive
rates must be recalculated from underlying records at every filter level.

The original Bus Matrix included a generated `review_key`. This implementation
uses the minimum composite source key instead, following the course fact-table
key rule. It preserves the original business grain and all four dimension roles.
