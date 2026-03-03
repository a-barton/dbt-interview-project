{% macro add_default_int_proptrack(column_name, default_value = 0) %}
    (CASE
        WHEN {{ column_name }} IS NULL OR TRIM({{ column_name }}) = '' OR {{ column_name }} = 0  THEN CAST({{default_value}} AS INT)
        WHEN REGEXP_REPLACE(TRIM({{ column_name }}), '^[0-9]+$', '') <> '' THEN {{ default_value }}
        ELSE CAST(TRIM({{ column_name }}) AS INT)
    END)
{% endmacro %}