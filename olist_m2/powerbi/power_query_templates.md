# Power Query M templates

Create each named query separately in Power BI Desktop: **Transform data → New Source → Blank Query → Advanced Editor**. Paste only that query's code block. The table names must match the names below because the DAX measures refer to them.

These queries target current **64-bit Windows Power BI Desktop** and the Snowflake connector 2.0. First create two **Text** parameters with **Manage Parameters**:

| Parameter | Current value |
|---|---|
| `pSnowflakeServer` | `shbycyk-nzb78392.snowflakecomputing.com` |
| `pSnowflakeRole` | Your existing role with read access to the project schema, or an empty string to use your default role |

The server hostname above has been verified in Snowflake. Use your own Snowflake account and existing read-capable role. Use **Import** mode. Enter credentials in the connector sign-in window, never in these queries.

## Olist Schema — disable Enable load

```powerquery
let
    RoleName = if pSnowflakeRole = null then "" else Text.Trim(pSnowflakeRole),
    Options = if RoleName = "" then
        [Implementation = "2.0", CreateNavigationProperties = false]
    else
        [Implementation = "2.0", CreateNavigationProperties = false, Role = RoleName],
    Source = Snowflake.Databases(pSnowflakeServer, "COMPUTE_WH", Options),
    Database = Source{[Name = "OLIST_M2", Kind = "Database"]}[Data],
    Schema = Database{[Name = "DBT_YSUN217_M2_OLIST", Kind = "Schema"]}[Data]
in
    Schema
```

## Fact Reviews — enable load

```powerquery
let
    Source = #"Olist Schema"{[Name = "FACT_REVIEWS", Kind = "Table"]}[Data],
    Columns = Table.TransformColumnNames(Source, Text.Lower),
    Types = Table.TransformColumnTypes(Columns, {
        {"review_id", type text},
        {"order_id", type text},
        {"review_creation_date_key", Int64.Type},
        {"review_answer_date_key", Int64.Type},
        {"purchase_date_key", Int64.Type},
        {"customer_key", type text},
        {"customer_geography_key", type text},
        {"order_status_key", type text},
        {"review_score", Int64.Type},
        {"review_count", Int64.Type},
        {"positive_review_flag", type logical},
        {"has_comment_flag", type logical},
        {"days_to_answer", Int64.Type}
    })
in
    Types
```

## Customer — enable load

```powerquery
let
    Source = #"Olist Schema"{[Name = "DIM_CUSTOMER", Kind = "Table"]}[Data],
    Columns = Table.TransformColumnNames(Source, Text.Lower),
    Types = Table.TransformColumnTypes(Columns, {
        {"customer_key", type text},
        {"customer_unique_id", type text},
        {"customer_zip_code_prefix", type text},
        {"first_order_date", type date},
        {"last_order_date", type date},
        {"order_count", Int64.Type},
        {"is_repeat_customer", type logical}
    })
in
    Types
```

## Customer Geography — enable load

```powerquery
let
    Source = #"Olist Schema"{[Name = "DIM_GEOGRAPHY", Kind = "Table"]}[Data],
    Columns = Table.TransformColumnNames(Source, Text.Lower),
    Types = Table.TransformColumnTypes(Columns, {
        {"geography_key", type text},
        {"zip_code_prefix", type text},
        {"latitude", type number},
        {"longitude", type number},
        {"has_geolocation", type logical}
    })
in
    Types
```

## Order Status — enable load

```powerquery
let
    Source = #"Olist Schema"{[Name = "DIM_ORDER_STATUS", Kind = "Table"]}[Data],
    Columns = Table.TransformColumnNames(Source, Text.Lower),
    Types = Table.TransformColumnTypes(Columns, {
        {"order_status_key", type text},
        {"is_delivered", type logical},
        {"is_canceled_or_unavailable", type logical}
    })
in
    Types
```

## Calendar Base — disable Enable load

```powerquery
let
    Source = #"Olist Schema"{[Name = "DIM_DATE", Kind = "Table"]}[Data],
    Columns = Table.TransformColumnNames(Source, Text.Lower),
    CalendarOnly = Table.SelectRows(Columns, each [date_member_type] = "Calendar"),
    Types = Table.TransformColumnTypes(CalendarOnly, {
        {"date_key", Int64.Type},
        {"full_date", type date},
        {"day_of_week_number", Int64.Type},
        {"day_of_month", Int64.Type},
        {"week_of_year", Int64.Type},
        {"month_number", Int64.Type},
        {"quarter_number", Int64.Type},
        {"year_number", Int64.Type},
        {"is_weekend", type logical},
        {"is_national_holiday", type logical},
        {"is_optional_observance", type logical}
    })
in
    Types
```

## Review Answer Date — enable load

```powerquery
let
    Source = #"Calendar Base"
in
    Source
```

## Review Creation Date — enable load

```powerquery
let
    Source = #"Calendar Base"
in
    Source
```

## Purchase Date — enable load

```powerquery
let
    Source = #"Calendar Base"
in
    Source
```

The three loaded date queries have distinct roles. Mark each as a date table using `full_date`. The `1900-01-01` and `9999-12-31` special members remain in Snowflake but are excluded from these calendars so the date column stays continuous.

These templates have been reviewed against the model's column names and Microsoft documentation. They require execution and refresh in Power BI Desktop with your connection parameters before the connection is considered verified.
