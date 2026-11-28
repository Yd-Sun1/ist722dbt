
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select orderid
from analytics.dbt_ysun217_m2_northwind.fact_order_fulfillment
where orderid is null



  
  
      
    ) dbt_internal_test