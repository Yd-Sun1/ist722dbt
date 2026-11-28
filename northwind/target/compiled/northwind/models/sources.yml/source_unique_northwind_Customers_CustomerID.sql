
    
    

select
    CustomerID as unique_field,
    count(*) as n_records

from raw.northwind.Customers
where CustomerID is not null
group by CustomerID
having count(*) > 1


