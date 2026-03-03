{% macro add_default_numeric(column_name,precision = 38, scale = 10) %}
    (CASE
        WHEN {{ column_name }} IS NULL THEN CAST(0 AS NUMERIC({{ precision }}, {{ scale }}))
        WHEN {{ column_name }}::VARCHAR = '' THEN CAST(0 AS NUMERIC({{ precision }}, {{ scale }}))
        ELSE {{ column_name }}::NUMERIC({{ precision }}, {{ scale }})
    END)
{% endmacro %}
