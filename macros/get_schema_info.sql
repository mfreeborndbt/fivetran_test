{% macro get_tables_in_schema() %}
    {% set query %}
        show tables in MILES_F_FIVETRAN.S3
    {% endset %}
    
    {% set results = run_query(query) %}
    
    {% if execute %}
        {{ log("Tables in MILES_F_FIVETRAN.S3:", info=True) }}
        {% for row in results %}
            {{ log(row.values(), info=True) }}
        {% endfor %}
    {% endif %}
{% endmacro %}


{% macro get_columns_for_table(table_name) %}
    {% set query %}
        show columns in MILES_F_FIVETRAN.S3.{{ table_name }}
    {% endset %}
    
    {% set results = run_query(query) %}
    
    {% if execute %}
        {{ log("Columns in " ~ table_name ~ ":", info=True) }}
        {% for row in results %}
            {{ log(row.values(), info=True) }}
        {% endfor %}
    {% endif %}
{% endmacro %}

