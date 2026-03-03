{% macro get_column_type(model_name) %}
  {% set relation = ref(model_name) %}
  {% set dict = ({"name":"type"}) %}
  {% set columns = adapter.get_columns_in_relation(relation) -%}
  
  {% for column in columns %}
    {%- set _ = dict.update({column.name: column.data_type}) -%}

  {% endfor %}  
  
  {{ print(dict) }}
  {{ return(dict) }}
{% endmacro %}