{% macro to_date(column_name) %}
       (case 
              when {{column_name}} not like ('____-__-__%') then null
              else cast(to_date(coalesce({{column_name}}, null), 'yyyy-mm-dd') as date) 
       end) 
{% endmacro %}

