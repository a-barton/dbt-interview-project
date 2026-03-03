{% macro to_varchar(column_name, length=65535) %}
    (
        case 
            when {{ column_name }} is null then null
            when {{ column_name }}::text = '' then null
            else cast({{ column_name }} as varchar({{ length }}))
        end
    )
{% endmacro %}
