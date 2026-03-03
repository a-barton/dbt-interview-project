{% macro add_default_boolean(column_name) %}
    case
        when lower({{column_name}}) = 'false' then false
        When lower({{column_name}}) = 'true' then true
        else NULL
    end
{% endmacro %}
