{% macro to_timestamp(column_name) %}
    (case 
        -- Handle empty or null strings
        when {{column_name}} = '' OR {{column_name}} is null then null

        -- Match ISO 8601 format with 'T' and 'Z' (e.g., 2024-09-10T14:30:00Z)
        when {{column_name}} like '____-__-__T__:__:__%Z' then 
            cast(replace({{column_name}}, 'Z', '') as timestamp) -- Strip the 'Z' before casting
        
        -- Match standard timestamp format (e.g., 2024-09-10 14:30:00)
        when {{column_name}} like '____-__-__ __:__:__%' then 
            cast(to_timestamp({{column_name}}, 'YYYY-MM-DD HH24:MI:SS') as timestamp)

        -- Add more patterns here if needed for other formats
        else null
    end)
{% endmacro %}

