{% macro add_default_date(column_name,column_type='date',format='YYYY-MM-DD', defaultdate = '1900-01-01') %}
    (CASE
        WHEN {{ column_name }} IS NULL 
        {% if defaultdate is not none %}
        THEN CAST( '{{defaultdate}}' AS DATE)
        {% else %}
            THEN NULL
        {% endif %}

        {% if column_type == 'string' %}
            WHEN {{ column_name }} = '00000000' or {{ column_name }} = '?'
            {% if defaultdate is not none %}
                THEN CAST( '{{defaultdate}}' AS DATE)
            {% else %}
                THEN NULL
            {% endif %}
            WHEN try_cast({{column_name}} AS DATE) is NOT NULL
                THEN CAST(TO_DATE({{column_name}}, '{{format}}') AS DATE)
            {% if defaultdate is not none %}
                ELSE CAST('{{ defaultdate }}' AS DATE)
            {% else %}
                ELSE NULL
            {% endif %}

        {% elif column_type == 'date' %}
            ELSE CAST(TO_DATE({{ column_name }},'yyyy-mm-dd') AS DATE)

        {% elif column_type == 'float' %}
            ELSE TO_DATE(SUBSTRING ({{ column_name }}, 1,8),'{{ format }}')

        {% endif %}
    END)
{% endmacro %}
 
