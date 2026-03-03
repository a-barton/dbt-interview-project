{% macro to_int(column_name) %}
    (
        CASE 
            WHEN {{column_name}} ~ '[0-9]+\.[0-9]+' THEN CAST(regexp_substr({{column_name}},'[0-9]+') AS INTEGER)
            WHEN {{column_name}} ~ '[0-9]+' THEN CAST({{column_name}} AS INTEGER)
            ELSE NULL
        END
    )
{% endmacro %}



