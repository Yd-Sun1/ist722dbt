
    
    

select
    CategoryID as unique_field,
    count(*) as n_records

from raw.northwind.Categories
where CategoryID is not null
group by CategoryID
having count(*) > 1


