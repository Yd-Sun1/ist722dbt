
    
    

select
    ProductID as unique_field,
    count(*) as n_records

from raw.northwind.Products
where ProductID is not null
group by ProductID
having count(*) > 1


