





with validation_errors as (

    select
        orderid, productkey
    from analytics.dbt_ysun217_m2_northwind.fact_sales
    group by orderid, productkey
    having count(*) > 1

)

select *
from validation_errors


