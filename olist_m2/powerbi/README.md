# Customer Reviews in Power BI Desktop

Use a current **64-bit Windows Power BI Desktop** version; the Snowflake 2.0 connector in these templates requires 64-bit Desktop. This handoff uses Import mode and the existing Snowflake star schema. Build and test `FACT_REVIEWS` first. No CSV export or new Power BI fact key is needed.

## Connect and load

The verified server is `shbycyk-nzb78392.snowflakecomputing.com`. Set `pSnowflakeRole` to your own existing role with read access; leaving it empty uses your account's default role.

1. In Power BI Desktop, choose **Get data → Blank query** to open Power Query. Follow `power_query_templates.md`: create the two Text parameters, then paste each complete query block into a separate Blank Query. Keep the query names exactly as shown.
2. When the Snowflake connection prompts for credentials, sign in with your Snowflake account. The templates use warehouse `COMPUTE_WH` and load an Import model. Disable load for `Olist Schema` and `Calendar Base`; load the seven named model tables.
3. Click **Close & Apply**. The role needs access to warehouse `COMPUTE_WH`, database `OLIST_M2`, schema `DBT_YSUN217_M2_OLIST`, and SELECT access to `FACT_REVIEWS`, `DIM_CUSTOMER`, `DIM_GEOGRAPHY`, `DIM_ORDER_STATUS` and `DIM_DATE`. Use your existing role with this access. Do not put a password in M code.
4. In **Model view**, confirm the seven loaded tables have **Storage mode = Import**. The DAX measures below then calculate from imported review rows; the M templates do not push a distinct-count aggregation to Snowflake.

## Create the relationships

Remove any automatically detected relationship that conflicts with this table. All six relationships are **one-to-many**, **active**, with **single** filtering from the dimension to `Fact Reviews`.

| One side | Many side |
|---|---|
| `Customer[customer_key]` | `Fact Reviews[customer_key]` |
| `Customer Geography[geography_key]` | `Fact Reviews[customer_geography_key]` |
| `Order Status[order_status_key]` | `Fact Reviews[order_status_key]` |
| `Review Answer Date[date_key]` | `Fact Reviews[review_answer_date_key]` |
| `Review Creation Date[date_key]` | `Fact Reviews[review_creation_date_key]` |
| `Purchase Date[date_key]` | `Fact Reviews[purchase_date_key]` |

Mark each of the three date tables using `full_date`. Sort `month_name` by `month_number`. `year_month` sorts chronologically as `YYYY-MM`.

Use **Review Answer Date** for the normal review trend. **Review Creation Date** is when the survey was sent; **Purchase Date** groups reviews by the order's purchase period. Date slicers from different roles intersect, so the first page only needs an Answer Date slicer. The other roles can support later pages.

Use `Customer Geography[state]` or its region → state → city hierarchy for the order's customer location. Hide the latest-address columns in `Customer` from report view. Keep `Customer[order_count]` hidden too; it describes all customer orders and must not be summed over review records.

`review_id + order_id` is the fact's composite primary key. Neither identifier is unique alone. No relationship uses that pair, so Power BI does not need a synthetic review key. Do not join this fact to `Fact Order Items`, and do not use product or seller slicers on the review page.

## Add measures and make the page

Paste each definition from `measures.dax` separately using **Modeling → New measure**. Format scores to 2 decimal places, rates as percentages, review/order counts as whole numbers, and answer days to 2 decimal places. Hide the foreign keys, `review_count`, `positive_review_flag`, `has_comment_flag` and `days_to_answer` from report view so authors use the explicit measures. Keep `review_score` visible with **Do not summarize** for the score-distribution axis; use Average Review Score for score cards and comparisons.

A compact first page can show Review Count, Average Review Score and Positive Review Rate cards, a monthly trend by Answer Date, a score distribution, and a state comparison. Positive means 4–5 stars. Comment Rate counts a nonblank message; a title by itself does not count. Days to Answer measures calendar-day boundaries, not elapsed 24-hour periods.

Review Count and Reviewed Orders are distinct measures: one order can have more than one review record. Average scores and percentages must be calculated from the filtered review rows; do not average the visible monthly or state averages. The source includes reviews for all order statuses. Use an explicit status slicer if needed; do not silently exclude canceled or unavailable orders. This model does not provide an overall survey response rate.

## Check before sharing

With no slicers or report filters, the current source dataset gives:

| Check | Expected value |
|---|---:|
| Review Count | 99,224 |
| Reviewed Orders | 98,673 |
| Score sum, for validation only | 405,471 |
| Average Review Score | 4.0864206240 |
| Positive Reviews | 76,470 |
| Positive Review Rate | 77.06804805% |
| Commented Reviews | 40,950 |
| Average Days to Answer | 2.5822684028 |

Run the statements in `powerbi/verify_customer_reviews.sql` in a Snowflake worksheet after `FACT_REVIEWS` has been built; select warehouse `COMPUTE_WH` in that worksheet. They contain fully qualified object names and can be pasted directly. The separate file under `analyses/` contains dbt Jinja expressions and must be compiled by dbt before use in a worksheet. Dashboard queries require only the five mart tables listed above. The raw baseline and orders-without-items checks also read `RAW.ORDER_REVIEWS` or `RAW.ORDER_ITEMS`; if your role only reads marts, use the model owner's source-validation results for those checks.

Check all five score buckets as well: 1 = 11,424; 2 = 3,151; 3 = 8,179; 4 = 19,142; 5 = 57,328. Also confirm the duplicate-pair query returns no rows, unknown-member count is 0, calendar-days sum is 256,223, and 759 review records belong to orders with no item rows. Each order status and each state/month count should reconcile to the Snowflake verification queries. Repeat one state and one month with the same filters in both tools. Finally run **Refresh** once using the intended connection and role.

The expected totals come from the supplied source data. M and DAX have been statically reviewed; an actual Power BI connection and refresh have not been executed as part of these templates.

## Official references

- [Microsoft: Snowflake connector](https://learn.microsoft.com/en-us/power-query/connectors/snowflake)
- [Microsoft: star schema and consistent grain](https://learn.microsoft.com/en-us/power-bi/guidance/star-schema)
- [Microsoft: active relationships and date roles](https://learn.microsoft.com/en-us/power-bi/guidance/relationships-active-inactive)
- [Microsoft: date table requirements](https://learn.microsoft.com/en-us/power-bi/guidance/model-date-tables)
