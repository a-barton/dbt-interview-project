{% macro add_default_bigint(column_name,default_value = 0) %}
    (CASE
        WHEN {{ column_name }} IS NULL OR TRIM({{ column_name }}) = '' OR {{ column_name }} = 0 THEN CAST({{default_value}} AS BIGINT)
        ELSE {{ column_name }}::BIGINT
    END)
{% endmacro %}
