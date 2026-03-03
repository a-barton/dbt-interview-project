{#
       Description:
              Converts various data types to timestamp format with default fallback value and optional timezone conversion.
              Handles null values, invalid data, and different input formats (string, datetime, float).
              Returns '1900-01-01 00:00:00' as default for null or invalid values.
       
       Parameters:
              - column_name (required): 
                            The name of the column to be converted to timestamp
              
              - column_type (optional, default: 'datetime'): 
                            The data type of the input column
                            Accepted values: 'string', 'datetime', 'float'
                            - 'string': Handles text-based dates, checks for invalid values ('0', '', 'nan')
                            - 'datetime': Processes existing datetime/timestamp columns
                            - 'float': Converts numeric timestamps (requires at least 14 digits)
              
              - format (optional, default: 'YYYY-MM-DD HH24:MI:SS'): 
                            The timestamp format pattern for parsing the input
                            Uses Snowflake/Redshift timestamp format syntax
              
              - treat_as_utc (optional, default: false): 
                            Boolean flag indicating if the input timestamp should be treated as UTC
                            Must be used in conjunction with to_tz parameter
              
              - to_tz (optional, default: null): 
                            Target timezone for conversion (e.g., 'America/New_York', 'Europe/London')
                            Only applies when treat_as_utc is true
                            Converts from UTC to the specified timezone

              - remove_outer_quotes (optional, default: false)
                            Boolean flag indicating if outer quotes should be removed from string inputs
       
       Returns:
              A CASE statement that evaluates to a TIMESTAMP value
       
       Example Usage:
              {{ add_default_datetime('created_date', 'string', 'YYYY-MM-DD', true, 'America/New_York', false) }}
#}

{% macro add_default_datetime(column_name,column_type='datetime',format = 'YYYY-MM-DD HH24:MI:SS',treat_as_utc = false, to_tz=null, remove_outer_quotes=false ) %}
       
       {%- if remove_outer_quotes and column_type  == 'string' -%}
              {# remove outer quotes when column type is string or float #}
              {%- set replacement = '\\\\1' -%}
              {%- set column_name = "REGEXP_REPLACE(" ~ column_name ~ ", '^\"(.*)\"$', '" ~ replacement ~ "')" -%}
       {%- endif -%}

       (case 
              when {{column_name}} is null then CAST('1900-01-01 00:00:00' as timestamp)

              {% if column_type == 'string' %}
                     WHEN trim(lower({{ column_name }})) in ('0', '', 'nan') THEN CAST('1900-01-01 00:00:00' AS timestamp)
                     WHEN try_cast({{column_name}} AS timestamp) is NOT NULL THEN
                            {% if treat_as_utc and to_tz %}
                                   CONVERT_TIMEZONE('UTC', '{{ to_tz }}', CAST(TO_TIMESTAMP({{ column_name }}, '{{ format }}') AS timestamp))
                            {% else %}
                                   CAST(TO_TIMESTAMP({{ column_name }}, '{{ format }}') AS timestamp)
                            {% endif %}
                     ELSE CAST('1900-01-01 00:00:00' AS timestamp)
        
              {% elif column_type == 'datetime' %}
                     {% if treat_as_utc and to_tz %}
                           ELSE CONVERT_TIMEZONE('UTC', '{{ to_tz }}',CAST(TO_TIMESTAMP({{ column_name }}, '{{ format }}') AS timestamp))
                     {% else %}
                            ELSE CAST(to_timestamp({{column_name}}, '{{format}}') as timestamp)
                     {% endif %}

              {% elif column_type == 'float' %}
                       WHEN LENGTH(CAST({{column_name}}  AS VARCHAR)) >= 14
                         THEN to_timestamp(LEFT (CAST({{column_name}} AS VARCHAR), 14) , '{{format}}')
                       ELSE CAST('1900-01-01 00:00:00' AS timestamp)
                       
              {% endif %}
       end) 
{% endmacro %}