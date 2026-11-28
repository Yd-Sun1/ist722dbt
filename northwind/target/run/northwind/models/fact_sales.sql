
  
    

create or replace transient table analytics.dbt_ysun217_m2_northwind.fact_sales
    

    
    
    
    
    as (with stg_orders as (
    select
        orderid,
        md5(cast(coalesce(cast(customerid as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as customerkey,
        md5(cast(coalesce(cast(employeeid as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as employeekey,
        to_char(to_date(orderdate), 'YYYYMMDD')::int as orderdatekey
    from raw.northwind.Orders
),
stg_order_details as (
    select
        orderid,
        md5(cast(coalesce(cast(productid as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as productkey,
        quantity,
        quantity * unitprice as extendedpriceamount,
        quantity * unitprice * discount as discountamount,
        quantity * unitprice * (1 - discount) as soldamount
    from raw.northwind.Order_Details
)
select
    o.orderid,
    o.customerkey,
    o.employeekey,
    o.orderdatekey,
    od.productkey,
    od.quantity,
    od.extendedpriceamount,
    od.discountamount,
    od.soldamount
from stg_orders o
join stg_order_details od on o.orderid = od.orderid
    )
;


  