
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

select
    SupplierID as unique_field,
    count(*) as n_records

from raw.northwind.Suppliers
where SupplierID is not null
group by SupplierID
having count(*) > 1



  
  
      
    ) dbt_internal_test