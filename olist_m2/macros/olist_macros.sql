{# Hash natural keys with MD5. The null marker and separator follow
   dbt_utils.generate_surrogate_key conventions. No package is required. #}
{% macro generate_surrogate_key(field_list) %}
{%- set parts = [] -%}
{%- for f in field_list -%}
    {%- do parts.append("coalesce(cast(" ~ f ~ " as varchar), '_dbt_utils_surrogate_key_null_')") -%}
{%- endfor -%}
md5(cast({{ parts | join(" || '-' || ") }} as varchar))
{%- endmacro %}

{# Unknown-member key for every hash-keyed dimension (Bus Matrix: '-1'). #}
{% macro unknown_key() %}'-1'{% endmacro %}

{# Lowercase city names, trim spaces and remove accents. #}
{% macro normalize_city(col) %}
translate(lower(trim({{ col }})),
          'áàâãäéèêëíìîïóòôõöúùûüçñ',
          'aaaaaeeeeiiiiooooouuuucn')
{% endmacro %}

{# YYYYMMDD integer from a date or timestamp. #}
{% macro date_key(col) %}
cast(extract(year from cast({{ col }} as date)) * 10000
     + extract(month from cast({{ col }} as date)) * 100
     + extract(day from cast({{ col }} as date)) as integer)
{% endmacro %}

{# Snowflake ISO week number. #}
{% macro iso_week(col) %}weekiso({{ col }}){% endmacro %}

