
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with child as (
    select customerkey as from_field
    from analytics.dbt_ysun217_m2_northwind.fact_order_fulfillment
    where customerkey is not null
),

parent as (
    select customerkey as to_field
    from analytics.dbt_ysun217_m2_northwind.dim_customer
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null



  
  
      
    ) dbt_internal_test