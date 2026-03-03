{# 
  Macro: add_data_load_datetime
  Purpose: Emit SQL expressions to produce a data_load_date (and optionally data_load_time)
           from an input column. Handles input types: date, timestamp/datetime, and string.
  Parameters:
    - column_name: source column name (default "_fivetran_synced")
    - column_type: one of 'date','timestamp','datetime','string' (default 'timestamp')
    - format: format string used when parsing string inputs (default 'YYYY-MM-DD HH24:MI:SS')
    - tz: target timezone for convert_timezone() (default 'Australia/Sydney')
    - date_alias: alias for the date column (default 'data_load_date')
    - time_alias: alias for the time column (default 'data_load_time')
  Behavior:
    - If column_type indicates date-only, emit only a date expression.
    - If column_type indicates datetime/timestamp, emit both date and time expressions
      after applying convert_timezone().
    - If column_type is string, inspect the format to detect if it contains time tokens;
      parse accordingly and emit date-only or date+time.
    - Fallback: attempt timestamp path and emit date-only.
#}
{% macro add_data_load_datetime(column_name="_fivetran_synced", column_type='timestamp', format = 'YYYY-MM-DD HH24:MI:SS', tz="Australia/Sydney", date_alias="data_load_date", time_alias="data_load_time") -%}
{%- set ct = column_type | lower -%}
{%- set fmt = (format or '') | string | lower -%}

{# detect time tokens in format strings (common tokens + ':' fallback) #}
{%- set has_time_token = ('hh' in fmt) or ('hh24' in fmt) or ('hh12' in fmt) or ('mi' in fmt) or ('ss' in fmt) or (':' in fmt) -%}

{%- if ct == 'date' -%}
  -- input is already a date
  CAST({{ column_name }} AS date) AS {{ date_alias }}
{%- elif ct == 'datetime' or ct == 'timestamp' -%}
  -- input is a datetime/timestamp -> emit both date and time (apply timezone)
  trunc(convert_timezone('{{ tz }}', {{ column_name }}::timestamp)) AS {{ date_alias }},
  CAST(convert_timezone('{{ tz }}', {{ column_name }}::timestamp) AS time) AS {{ time_alias }}
{%- elif ct == 'string' -%}
  {%- if has_time_token -%}
    -- string contains date+time per format: parse to timestamp then emit date+time with timezone
    trunc(convert_timezone('{{ tz }}', to_timestamp({{ column_name }}, '{{ format }}'))) AS {{ date_alias }},
    CAST(convert_timezone('{{ tz }}', to_timestamp({{ column_name }}, '{{ format }}')) AS time) AS {{ time_alias }}
  {%- else -%}
    -- string contains date-only per format: parse to date only
    to_date({{ column_name }}, '{{ format }}') AS {{ date_alias }}
  {%- endif -%}
{%- else -%}
  -- fallback: try timestamp path (emit date-only)
  trunc(convert_timezone('{{ tz }}', {{ column_name }}::timestamp)) AS {{ date_alias }}
{%- endif -%}
{%- endmacro %}