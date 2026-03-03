{% macro add_default_int(column_name, default_value = 0) %}
    (CASE
        
        -- 1) Handle NULL, empty string, or treat '0' as invalid if needed
        --    If the value is NULL, blank, or equals '0', return the default value.
        WHEN {{ column_name }} IS NULL OR TRIM({{ column_name }}) = '' OR {{ column_name }} = 0  THEN CAST({{default_value}} AS INT)
       
        --2) Need to be updated
        WHEN REGEXP_REPLACE(TRIM({{ column_name }}), '[^0-1]', '') = '' THEN CAST({{default_value}} AS INT)
        
        -- 3) Pure integer (positive or negative)
        WHEN TRIM({{ column_name }}) ~ '^[+-]?[0-9]+$'
        THEN CAST(TRIM({{ column_name }}) AS INT)

        
        -- 3) Pure decimal number
        --    When the value is a valid decimal (e.g., 1.23, -0.5), convert to DECIMAL first,
        --    then round it to nearest integer, then cast to INT.
        WHEN TRIM({{ column_name }}) ~ '^[+-]?[0-9]*\.[0-9]+$'
        THEN CAST(ROUND(CAST(TRIM({{ column_name }}) AS DECIMAL(38,10))) AS INT)
        
        -- 4) Anything else (strings, mixed content, invalid numbers
        --    Fallback to default value.
        ELSE CAST({{ default_value }} AS INT)

    END)
{% endmacro %}