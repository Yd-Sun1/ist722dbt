
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  





with validation_errors as (

    select
        OrderID, ProductID
    from raw.northwind.Order_Details
    group by OrderID, ProductID
    having count(*) > 1

)

select *
from validation_errors



  
  
      
    ) dbt_internal_test