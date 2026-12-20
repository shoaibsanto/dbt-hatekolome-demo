{# [Topic 9: Macros] A macro is a Jinja function. Write the SQL once, call it anywhere. #}
{% macro clean_email(column_name) %}
    lower(trim({{ column_name }}))
{% endmacro %}
