





with validation_errors as (

    select
        OrderID, ProductID
    from raw.northwind.Order_Details
    group by OrderID, ProductID
    having count(*) > 1

)

select *
from validation_errors


