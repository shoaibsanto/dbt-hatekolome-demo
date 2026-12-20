{# [Topic 6: Tests + Topic 9: Macros] A custom generic test: a macro starting with "test".
   A test passes when its query returns zero rows. Use it in YAML as `- positive_value`. #}
{% test positive_value(model, column_name) %}
select {{ column_name }}
from {{ model }}
where {{ column_name }} <= 0
{% endtest %}
