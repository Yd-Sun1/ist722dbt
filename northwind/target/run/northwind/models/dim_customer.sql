
  
    

create or replace transient table analytics.dbt_ysun217_m2_northwind.dim_customer
    

    
    
    
    
    as (with stg_customers as (
    select * from raw.northwind.Customers
)
select
    md5(cast(coalesce(cast(customerid as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as customerkey,
    customerid,
    companyname,
    contactname,
    contacttitle,
    address as customeraddress,
    city as customercity,
    region as customerregion,
    postalcode as customerpostalcode,
    country as customercountry,
    phone as customerphone,
    fax as customerfax
from stg_customers
    )
;


  