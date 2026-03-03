{% macro add_default_geo(column_name) %}
    {{ column_name }}::FLOAT

{% endmacro %}
