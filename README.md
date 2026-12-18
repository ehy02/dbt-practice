# dbt 기초 실습 프로젝트

## 프로젝트 구조
123456768789111111111111222222222
```
dbt_practice/ 
├── dbt_project.yml          # 프로젝트 설정 (필수)
├── profiles.yml             # DB 연결 정보 (보통 ~/.dbt/에 위치)
│
├── seeds/                   # CSV → DB 테이블로 로드
│   ├── raw_customers.csv
│   └── raw_orders.csv
│
├── models/
│   ├── schema.yml           # 문서 & 테스트 정의
│   ├── staging/             # 원본 클렌징 (VIEW)
│   │   ├── stg_customers.sql
│   │   └── stg_orders.sql
│   └── marts/               # 비즈니스 집계 (TABLE)
│       ├── customers.sql
│       └── monthly_revenue.sql
│
├── macros/                  # 재사용 Jinja 함수
│   └── cents_to_won.sql
│
└── analyses/                # 탐색용 쿼리 (실행 안 됨)
    └── customer_analysis.sql
```

## 핵심 개념 요약

| 개념 | 설명 | 키워드 |
|------|------|--------|
| **Model** | SQL 파일 하나 = 하나의 뷰/테이블 | `SELECT` 문만 작성 |
| **ref()** | 다른 모델 참조 → DAG 자동 생성 | `{{ ref('model_name') }}` |
| **source()** | 외부 원본 테이블 참조 | `{{ source('schema', 'table') }}` |
| **Materialization** | view / table / incremental / ephemeral | `dbt_project.yml` 설정 |
| **Test** | 데이터 품질 자동 검증 | `schema.yml` 에 정의 |
| **Macro** | Jinja 재사용 함수 | `{% macro %}` |
| **Seed** | CSV를 DB 테이블로 로드 | `dbt seed` |

## 실행 순서 (DuckDB 기준)

```bash
# 1. dbt 설치
pip install dbt-duckdb

# 2. profiles.yml을 홈 디렉토리로 복사
cp profiles.yml ~/.dbt/profiles.yml

# 3. 프로젝트 연결 확인
dbt debug

# 4. seed CSV 데이터 로드
dbt seed

# 5. 모든 모델 실행
dbt run

# 6. 데이터 품질 테스트
dbt test

# 7. 문서 생성 & 서버 실행
dbt docs generate
dbt docs serve
```

## DAG (의존성 그래프)

```
raw_customers (seed)          raw_orders (seed)
       │                             │
  stg_customers                 stg_orders
       │       ╲               ╱      │
       │         customers            │
       │                        monthly_revenue
       └────────────────────────────┘
```

## 주요 명령어

```bash
dbt run --select stg_customers          # 특정 모델만 실행
dbt run --select +customers             # customers + 모든 upstream
dbt run --select customers+             # customers + 모든 downstream
dbt test --select stg_customers         # 특정 모델 테스트만
dbt run --target prod                   # prod 환경으로 실행
```
