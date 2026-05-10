-- ============================================================
-- [개념] Staging 모델 - 주문 데이터 클렌징
-- ============================================================

with source as (

    select * from {{ ref('raw_orders') }}

),

renamed as (

    select
        id                              as order_id,
        customer_id,
        amount,
        status,
        cast(ordered_at as date)        as order_date,

        -- [개념] case when으로 파생 컬럼 추가
        case
            when status = 'completed' then true
            else false
        end                             as is_completed

    from source

)

select * from renamed
