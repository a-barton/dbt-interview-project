{% macro add_default_string(column_name, is_string=true, remove_leading_zeros=false,  strip_trailing_dot_zero=false, remove_outer_quotes=false) %}
    {%- set cleaned_column = column_name -%}
    
    {%- if remove_outer_quotes %}
        {%- set cleaned_column = "REGEXP_REPLACE(" ~ cleaned_column ~ ", '^\"(.*)\"$', '\\\\1')" -%}
    {%- endif %}

    {%- if remove_leading_zeros %}
        {%- set cleaned_column = "REGEXP_REPLACE(" ~ cleaned_column ~ ", '^0+', '')" -%}
    {%- endif %}

    {%- if strip_trailing_dot_zero %}
        {%- set cleaned_column = " split_part(" ~ cleaned_column ~ ", '.', 1)" -%}
    {%- endif %}

    (
        case
            {% if is_string %}
                when {{ cleaned_column }} is null or {{ cleaned_column }} = '' or  {{ cleaned_column }} = 'nan' then null
                else {{ cleaned_column }}
            {% else %}
                when {{ cleaned_column }} is null then null
                else cast({{ cleaned_column }} as varchar)
            {% endif %}
        end
    )
{% endmacro %}