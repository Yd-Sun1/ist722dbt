
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  





with validation_errors as (

    select
        orderid, productkey
    from analytics.dbt_ysun217_m2_northwind.fact_sales
    group by orderid, productkey
    having count(*) > 1

)

select *
from validation_errors



  
  
      
    ) dbt_internal_test