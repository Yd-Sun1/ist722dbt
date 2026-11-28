
    
    

select
    orderid as unique_field,
    count(*) as n_records

from analytics.dbt_ysun217_m2_northwind.fact_order_fulfillment
where orderid is not null
group by orderid
having count(*) > 1


