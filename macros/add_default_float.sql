{% macro add_default_float(column_name, data_type ='float', default_value = 0) %}
    {% if data_type == 'string' %}
        CASE 
          WHEN  {{ column_name }} IN ('?', '', 'nan')
          {% if default_value is not none %}
              THEN CAST({{default_value}} AS FLOAT)
          {% else %}
              THEN NULL
          {% endif %}
          
          WHEN TRY_CAST(
              CASE 
                  WHEN REGEXP_REPLACE({{ column_name }}, '[^0-9.-]', '') ~ '^\.[0-9]+$' THEN '0' || REGEXP_REPLACE({{ column_name }}, '[^0-9.-]', '') -- catch dot, number, remove all special character e.g. $ and handle decimal numbers starting with dot (e.g., '-.25' -> '-0.25')
                  ELSE REGEXP_REPLACE({{ column_name }}, '[^0-9.-]', '')
              END AS FLOAT
          ) IS NOT NULL
          THEN CAST(
            CASE 
                WHEN REGEXP_REPLACE({{ column_name }}, '[^0-9.-]', '') ~ '^\.[0-9]+$' THEN '0' || REGEXP_REPLACE({{ column_name }}, '[^0-9.-]', '')
                ELSE REGEXP_REPLACE({{ column_name }}, '[^0-9.-]', '')
            END AS FLOAT
          )

          ELSE CAST({{default_value}} AS FLOAT)
        END

    {%elif data_type == 'float' %}
    (CASE
        WHEN {{ column_name }} IS NULL 
          OR {{ column_name }} = ''  -- dont remove, it will impact legacy code
          OR lower({{ column_name }}) = 'nan' -- dont remove, it will impact legacy code
        THEN CAST({{default_value}} AS FLOAT)
        ELSE {{ column_name }}::FLOAT
    END)
    {% endif %}
{% endmacro %}
