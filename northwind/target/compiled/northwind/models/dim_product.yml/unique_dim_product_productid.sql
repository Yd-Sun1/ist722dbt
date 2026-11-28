
    
    

select
    productid as unique_field,
    count(*) as n_records

from analytics.dbt_ysun217_m2_northwind.dim_product
where productid is not null
group by productid
having count(*) > 1


