
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with child as (
    select requireddatekey as from_field
    from analytics.dbt_ysun217_m2_northwind.fact_order_fulfillment
    where requireddatekey is not null
),

parent as (
    select datekey as to_field
    from analytics.dbt_ysun217_m2_northwind.dim_date
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null



  
  
      
    ) dbt_internal_test