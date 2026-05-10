-- ============================================================
-- [개념] Mart 모델
--   - staging 모델을 JOIN/집계해서 비즈니스 질문에 답하는 최종 테이블
--   - ref()로 staging 모델을 참조 → dbt가 의존성 DAG를 자동 구성
--   - materialized: table (dbt_project.yml에서 설정)
-- ============================================================

with customers as (

    -- [핵심] ref('stg_customers') → staging 모델을 참조
    select * from {{ ref('stg_customers') }}

),

orders as (

    select * from {{ ref('stg_orders') }}

),

-- 고객별 주문 집계
order_summary as (

    select
        customer_id,
        count(*)                            as total_orders,
        sum(amount)                         as total_amount,
        sum(case when is_completed then amount else 0 end)
                                            as completed_amount,
        min(order_date)                     as first_order_date,
        max(order_date)                     as last_order_date
    from orders
    group by customer_id

),

final as (

    select
        c.customer_id,
        c.customer_name,
        c.email,
        c.country,
        c.created_date,

        -- 주문이 없는 고객도 포함 (LEFT JOIN)
        coalesce(o.total_orders, 0)         as total_orders,
        coalesce(o.total_amount, 0)         as total_amount,
        coalesce(o.completed_amount, 0)     as completed_amount,
        o.first_order_date,
        o.last_order_date,

        -- 고객 등급 분류 (파생 컬럼)
        case
            when coalesce(o.total_amount, 0) >= 50000 then 'VIP'
            when coalesce(o.total_amount, 0) >= 20000 then 'REGULAR'
            else 'NEW'
        end                                 as customer_tier

    from customers c
    left join order_summary o
        on c.customer_id = o.customer_id

)

select * from final
