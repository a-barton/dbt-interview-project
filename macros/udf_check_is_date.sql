{% macro udf_check_is_date(column_name) %}
    (case 
        when {{column_name}} ~ '^(\\d{4}-?(((0[13578]|10|12)-?((0[1-9])|([12][0-9])|30|31))|((0[469]|11)-?((0[1-9])|([12][0-9])|30))|(02-?((0[1-9])|([12][0-9])))))$' 
        then {{column_name}}
        else NULL 
    end)
{% endmacro %}
