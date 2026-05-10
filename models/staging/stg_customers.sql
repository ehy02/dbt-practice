-- ============================================================
-- [개념] Staging 모델
--   - 원본 데이터를 그대로 읽어서 컬럼명/타입만 정리
--   - 비즈니스 로직은 넣지 않음 (1:1 클렌징)
--   - materialized: view (dbt_project.yml에서 설정)
-- ============================================================

with source as (

    -- [핵심] ref() 대신 source()를 써서 raw 테이블을 참조
    -- seeds를 쓸 때는 ref()로 참조
    select * from {{ ref('raw_customers') }}

),

renamed as (

    select
        id                              as customer_id,
        name                            as customer_name,
        lower(email)                    as email,        -- 소문자 정규화
        country,
        cast(created_at as date)        as created_date

    from source

)

select * from renamed
