-- ============================================================
-- [개념] Macro
--   - Jinja 템플릿으로 재사용 가능한 SQL 함수를 만드는 기능
--   - {{ macro_name(args) }} 형태로 모델에서 호출
-- ============================================================

{% macro cents_to_won(column_name) %}
    ({{ column_name }} * 100)
{% endmacro %}


-- ============================================================
-- [개념] 조건부 매크로 - 어댑터(DB 종류)에 따라 다른 SQL 생성
-- ============================================================

{% macro current_timestamp() %}
    {% if target.type == 'duckdb' %}
        current_timestamp
    {% elif target.type == 'postgres' %}
        now()
    {% elif target.type == 'bigquery' %}
        current_timestamp()
    {% else %}
        current_timestamp
    {% endif %}
{% endmacro %}
