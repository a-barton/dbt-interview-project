{% macro to_double(column_name) %}
    (
        CASE
            WHEN {{ column_name }} IS NULL THEN NULL
            WHEN regexp_instr(
                trim(
                    CAST({{ column_name }} AS VARCHAR)
                ), 
                '^[0-9]+(\.[0-9]+)?$'
            ) > 0
                THEN CAST(
                    trim(
                        CAST({{ column_name }} AS VARCHAR)
                    ) AS DOUBLE PRECISION
                )
            ELSE NULL
        END
    )
{% endmacro %}
