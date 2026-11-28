
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

select
    orderid as unique_field,
    count(*) as n_records

from analytics.dbt_ysun217_m2_northwind.fact_order_fulfillment
where orderid is not null
group by orderid
having count(*) > 1



  
  
      
    ) dbt_internal_test