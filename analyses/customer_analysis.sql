-- ============================================================
-- [개념] Analysis 파일
--   - 모델로 만들지 않는 탐색용 쿼리
--   - dbt compile 하면 target/compiled/ 에 Jinja 렌더링된 SQL 생성
--   - dbt run으로는 실행되지 않음 (그냥 SQL 파일)
-- ============================================================

-- 국가별 고객 수 & 평균 주문금액
select
    country,
    count(distinct customer_id)     as customer_count,
    avg(total_amount)               as avg_total_amount,
    sum(case when customer_tier = 'VIP' then 1 else 0 end) as vip_count
from {{ ref('customers') }}
group by country
order by avg_total_amount desc
