
    
    

select
    OrderID as unique_field,
    count(*) as n_records

from raw.northwind.Orders
where OrderID is not null
group by OrderID
having count(*) > 1


