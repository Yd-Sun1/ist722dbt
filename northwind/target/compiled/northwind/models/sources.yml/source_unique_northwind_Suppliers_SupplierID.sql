
    
    

select
    SupplierID as unique_field,
    count(*) as n_records

from raw.northwind.Suppliers
where SupplierID is not null
group by SupplierID
having count(*) > 1


