-- ============================================================
-- [개념] 집계 Mart 모델 - 월별 매출 리포트
--   - strftime / date_trunc 으로 날짜 집계
--   - 여러 staging 모델을 조합하는 예시
-- ============================================================

with orders as (

    select * from {{ ref('stg_orders') }}

),

customers as (

    select * from {{ ref('stg_customers') }}

),

monthly as (

    select
        -- DuckDB 문법: strftime('%Y-%m', order_date)
        -- PostgreSQL 문법: date_trunc('month', order_date)
        strftime('%Y-%m', order_date)       as year_month,
        o.customer_id,
        c.country,
        o.status,
        count(*)                            as order_count,
        sum(o.amount)                       as revenue

    from orders o
    join customers c on o.customer_id = c.customer_id
    group by 1, 2, 3, 4

)

select * from monthly
order by year_month, country
