<div align="center">

# SHOE_LOGISTICS

### 신발 물류·발주·재고 통합 관리 시스템

공급업체 계약과 상품 정보 관리부터 발주, 배송, 입고, 재고 및 물류 이력까지 연결하는 JSP 기반 웹 물류 관리 시스템입니다.

![Java](https://img.shields.io/badge/Java-17-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)
![JSP](https://img.shields.io/badge/JSP-Jakarta%20EE-5382A1?style=for-the-badge)
![Oracle](https://img.shields.io/badge/Database-Oracle%20XE-F80000?style=for-the-badge&logo=oracle&logoColor=white)
![Tomcat](https://img.shields.io/badge/Apache%20Tomcat-10.1-F8DC75?style=for-the-badge&logo=apachetomcat&logoColor=black)
![Eclipse](https://img.shields.io/badge/IDE-Eclipse-2C2255?style=for-the-badge&logo=eclipseide&logoColor=white)

</div>

---

## 1. 프로젝트 소개

**Shoe_Logistics**는 신발 공급업체와 창고 사이에서 발생하는 발주 및 물류 업무를 통합 관리하기 위한 웹 애플리케이션입니다.

사용자 권한과 소속에 따라 접근 가능한 메뉴와 데이터 범위를 구분하고, 발주 요청부터 공급업체의 배송, 창고의 입고 확정, 재고 반영까지 업무 흐름을 연결합니다. 또한 공급업체 계약 기간, 배송 중 발생한 업무 문제, 사용자 알림 및 입출고 이력을 함께 관리합니다.

### 프로젝트 목표

- 사용자 권한과 소속에 따른 안전한 업무 접근 제어
- 공급업체·창고·상품 기준정보의 일관된 관리
- 발주 상태와 납품 예정일을 통한 구매 업무 추적
- 배송 및 입고 검수 결과와 재고 데이터의 연계
- 입출고 이력과 통계를 통한 물류 현황 확인

## 2. 실행 환경 및 설치 방법

### 필수 환경

- Java JDK 17
- Eclipse IDE (Dynamic Web Project 및 서버 연동 기능)
- Apache Tomcat 10.1
- Oracle Database (예시 연결 주소: `jdbc:oracle:thin:@localhost:1521:xe`)

### 1) 저장소 내려받기

```bash
git clone https://github.com/ppmm9155/Shoe_Logistics.git
```

Eclipse에서 **File → Import → Existing Projects into Workspace**를 선택하고 `Shoe_Logistics` 프로젝트를 가져옵니다.

### 2) Oracle 데이터베이스 준비

프로젝트의 `sql` 폴더에 있는 SQL을 순서대로 실행합니다.

1. `create_tables.sql` — 테이블, 제약조건 및 시퀀스 생성
2. `insert_data.sql` — 개발·테스트용 초기 데이터 입력

이미 테이블과 데이터가 존재하는 DB에서는 초기화 SQL을 중복 실행하지 않도록 주의합니다.

### 3) Tomcat DB 연결 설정

`src/main/webapp/META-INF/context.xml.example`을 참고해 같은 위치에 `context.xml`을 생성하고 본인의 Oracle 접속 정보로 수정합니다.

```xml
<Context>
    <Resource name="jdbc/OracleDB"
        auth="Container"
        type="javax.sql.DataSource"
        username="YOUR_DB_USERNAME"
        password="YOUR_DB_PASSWORD"
        driverClassName="oracle.jdbc.OracleDriver"
        factory="org.apache.tomcat.dbcp.dbcp2.BasicDataSourceFactory"
        url="jdbc:oracle:thin:@localhost:1521:xe"
        maxTotal="20"
        maxIdle="10"
        maxWaitMillis="5000" />
</Context>
```

- `username`, `password`, `url`은 각자 사용하는 Oracle 환경에 맞게 입력합니다.
- 애플리케이션은 JNDI 이름 `java:comp/env/jdbc/OracleDB`로 DataSource를 조회합니다.
- 실제 접속 정보가 들어 있는 `context.xml`은 저장소에 커밋하지 않습니다. `context.xml.example`을 참고해 개인 환경에 맞게 생성합니다.

### 4) Eclipse 및 Tomcat 설정

1. 프로젝트의 Java Build Path가 JavaSE-17을 사용하도록 설정합니다.
2. Targeted Runtimes에서 Apache Tomcat 10.1을 지정합니다.
3. 프로젝트를 우클릭하고 **Run As → Run on Server**를 선택합니다.
4. 브라우저에서 아래 주소로 접속합니다.

```text
http://localhost:8080/Shoe_Logistics/user/login.jsp
```

> 통계 화면의 Chart.js는 CDN을 사용하므로 해당 차트 화면을 표시할 때 인터넷 연결이 필요합니다.

## 3. 주요 기능

### 역할 1. 사용자 및 권한 관리

- 사용자 등록, 목록·상세 조회 및 정보 수정
- 사용자 활성화·비활성화
- 사용자 권한 변경 및 공급업체·창고 소속 배정
- 로그인·로그아웃 및 권한별 메뉴 제공
- 사용자 활동 기록 조회
- 문의사항 등록 및 관리자 답변 처리
- 권한별 대시보드와 물류 진행 현황 제공

### 역할 2. 공급업체·창고·상품 관리

- **공급업체 관리:** 공급업체 등록·조회·검색·수정, 계약 시작일 및 종료일 관리
- **계약 관리:** 계약 만료 업체 상태 동기화, 수동 계약 종료와 재활성화, 계약 변경 및 처리 이력 기록
- **창고 관리:** 창고 등록·조회·검색·수정 및 비활성화
- **상품 관리:** 신발 상품 등록·조회·검색·수정 및 비활성화
- **상품 식별:** SKU, 브랜드, 모델코드, 사이즈, 색상 및 공급단가 관리
- **발주 연계:** 계약 기간이 유효하지 않은 공급업체의 상품을 발주 선택 목록에서 제외하고, 신규 발주 저장 시 계약 기간을 다시 검증
- **거래 이력:** 공급업체별 발주 및 거래 내역 확인

> 계약 만료 업체 자동 종료는 관리자가 공급업체 목록에 접근할 때 만료 여부를 확인하고 상태를 동기화하는 방식입니다. 별도의 정기 예약 작업으로 실행되지는 않습니다.

### 역할 3. 발주 및 납품 일정 관리

- 창고 관리자의 신규 발주 요청 및 발주 수량 수정
- 관리자 발주 승인 및 반려
- 공급업체의 상품 준비 처리 및 공급 불가 거절
- 발주 상태별 목록·상세 조회 및 검색
- 발송 전 발주 취소와 발송 후 발주 종료 처리
- 납품 예정일 변경 및 일정 조회
- 배송·입고 모듈과 발주 상태 변경 연동

### 역할 4. 배송·업무 문제·알림 관리

- 공급업체의 배송 등록 및 재배송 등록
- 택배사·운송장 정보 관리
- 배송 상태 관리: 등록 대기, 배송 중, 배송 완료, 문제, 취소
- 배송 이력 및 발주 상세 정보 조회
- 주문 문제, 배송 문제, 납품 지연, 입고 검수 불일치 등록 및 처리
- 납품 지연 조건 확인 및 업무 문제 생성
- 관련 사용자 알림 생성, 목록 조회 및 읽음 처리

### 역할 5. 입출고·재고·통계 관리

- 배송 완료 발주의 입고 대상 조회
- 입고 시 상품·창고·수량 검수
- 검수 불일치 시 입고 보류 및 업무 문제·알림 처리
- 입고 확정 시 재고 수량 증가 및 입고(`IN`) 이력 기록
- 창고 관리자의 출고 등록 및 재고 수량 차감
- 출고(`OUT`) 이력 기록
- 창고별 재고 목록·상세 및 안전 재고 기준 관리
- 입출고 이력 검색
- 기간별·상품별 입출고 및 재고 통계 조회

## 4. 팀원 및 담당 역할

| 팀원 | 개발 역할 | 담당 영역 |
|---|---|---|
| [문선환](https://github.com/mssh20030323-netizen) [![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat&logo=github&logoColor=white)](https://github.com/mssh20030323-netizen) | 역할 1 | 사용자·권한 관리 및 공통 메뉴·화면 연결 |
| [김수혁](https://github.com/kimsu3513) [![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat&logo=github&logoColor=white)](https://github.com/kimsu3513) | 역할 2 | 공급업체·창고·상품 관리 |
| [황규원](https://github.com/CodeNameKyu) [![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat&logo=github&logoColor=white)](https://github.com/CodeNameKyu) | 역할 3 | 발주 및 납품 일정 관리 |
| [김민규](https://github.com/DeinoMB) [![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat&logo=github&logoColor=white)](https://github.com/DeinoMB) | 역할 4 | 배송·업무 문제·알림 관리 |
| [박기준](https://github.com/ppmm9155) [![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat&logo=github&logoColor=white)](https://github.com/ppmm9155) | 역할 5 | 입출고·재고·통계 관리 |


## 5. 화면 미리보기

현재 README에 표시할 실제 실행 화면 캡처는 별도로 추가할 수 있습니다. 실행 화면을 캡처한 뒤 `docs/screenshots/`에 저장하면 로그인, 대시보드, 발주, 배송, 재고 화면을 이 영역에 배치할 수 있습니다.

## 6. 사용자 권한

프로젝트의 **개발 담당 역할 1~5**와 애플리케이션에 로그인하는 **사용자 권한 1~3**은 서로 다른 구분입니다.

| 사용자 권한 | 사용자 유형 | 주요 접근 기능 |
|---|---|---|
| 1 | 관리자 | 사용자·권한, 기준정보, 발주 승인·관리, 배송·업무 문제, 입고·재고 및 통계 관리 |
| 2 | 공급업체 담당자 | 소속 업체 상품 조회, 발주 및 거래 이력, 상품 준비, 배송 등록·관리, 업무 문제 및 알림 |
| 3 | 창고 관리자 | 담당 창고 발주 요청, 납품 일정, 입고 검수·확정, 출고, 재고 및 물류 이력 |

서버 측에서 로그인 계정의 활성 상태, 권한 및 소속을 확인하고, 사용자에게 허용된 데이터만 조회·처리하도록 구성했습니다.

## 7. 주요 업무 흐름

<details>
<summary><strong>주요 업무 흐름도 펼쳐 보기</strong></summary>

```mermaid
flowchart TD
    A[창고 관리자<br/>발주 요청] --> B[관리자<br/>발주 승인 또는 반려]
    B -->|승인| C[공급업체<br/>상품 준비]
    C --> D[공급업체<br/>배송 등록]
    D --> E[배송 상태 관리<br/>배송 중 · 배송 완료]
    E --> F[창고 관리자<br/>입고 검수]
    F -->|검수 정상| G[입고 확정]
    G --> H[재고 수량 반영]
    G --> I[입고 IN 이력 저장]
    F -->|검수 불일치| J[업무 문제 등록 및 알림]
    J --> F
    H --> K[재고·입출고 통계 조회]
```

### 주요 상태 값

| 구분 | 상태 |
|---|---|
| 발주 | `REQUESTED`, `APPROVED`, `PREPARING`, `SHIPPED`, `RECEIVED`, `REJECTED`, `CANCELLED` |
| 배송 | `READY`, `SHIPPING`, `DELIVERED`, `PROBLEM`, `CANCELLED` |
| 업무 문제 | `OPEN`, `IN_PROGRESS`, `RESOLVED` |
| 입출고 | `IN`(입고), `OUT`(출고) |
| 문의 | `PENDING`, `ANSWERED` |

</details>

## 8. 기술 스택

| 구분 | 사용 기술 |
|---|---|
| Language | Java 17, JavaScript |
| Web | JSP, HTML5, CSS3 |
| Web Container | Apache Tomcat 10.1 |
| Java Web Specification | Jakarta Servlet / Web Application 6.0 환경 |
| Database | Oracle Database (XE 접속 설정 예시 포함) |
| DB Access | JDBC, JNDI DataSource, Apache Commons DBCP2 |
| IDE | Eclipse IDE |
| Chart | Chart.js (통계 화면 CDN 사용) |

## 9. 시스템 및 데이터베이스 구성

### 애플리케이션 구조

- **JSP:** 화면 출력, 사용자 입력 및 요청 처리
- **Bean:** 사용자·공급업체·상품·발주·배송·재고 등의 데이터 객체
- **DAO:** JDBC를 통한 Oracle 데이터 조회 및 변경
- **Common:** DB 연결, 권한 확인, 대시보드 및 상태·문자열 유틸리티

DB 연결은 Tomcat JNDI DataSource `jdbc/OracleDB`를 사용하며, 여러 SQL을 함께 처리해야 하는 주요 업무는 하나의 DB 연결에서 트랜잭션으로 처리합니다.

### 데이터베이스 테이블

`sql/create_tables.sql` 기준으로 총 15개 테이블을 사용합니다.

| 영역 | 테이블 |
|---|---|
| 사용자·권한 | `users`, `users_detail`, `supply_manager`, `storage_manager` |
| 기준정보 | `suppliers`, `storage`, `products` |
| 발주·배송 | `purchase_orders`, `shipments` |
| 재고·입출고 | `inventory`, `stock_io` |
| 업무 처리 | `order_issues`, `notifications`, `inquiries` |
| 활동 기록 | `activity_logs` |

주요 테이블은 외래 키로 연결되며, 숫자형 식별자를 위한 시퀀스도 `create_tables.sql`에서 생성합니다.

## 10. 프로젝트 문서

프로젝트 설계 자료는 아래 제목을 클릭하면 README 안에서 바로 펼쳐 볼 수 있습니다.

<details>
<summary><strong>전체 통합 흐름도</strong></summary>

<img src="docs/readme-previews/overall-integration-flow.png" alt="Shoe Logistics 전체 통합 흐름도" width="100%">

</details>

<details>
<summary><strong>파일 흐름도</strong></summary>

**1페이지. 전체 시스템 흐름**

<img src="docs/readme-previews/file-flow-page-01.png" alt="파일 흐름도 1페이지 - 전체 시스템 흐름" width="100%">

**2페이지. 사용자 관리**

<img src="docs/readme-previews/file-flow-page-02.png" alt="파일 흐름도 2페이지 - 사용자 관리" width="100%">

**3페이지. 기준정보 관리**

<img src="docs/readme-previews/file-flow-page-03.png" alt="파일 흐름도 3페이지 - 기준정보 관리" width="100%">

**4페이지. 발주 및 배송**

<img src="docs/readme-previews/file-flow-page-04.png" alt="파일 흐름도 4페이지 - 발주 및 배송" width="100%">

**5페이지. 입출고 및 재고**

<img src="docs/readme-previews/file-flow-page-05.png" alt="파일 흐름도 5페이지 - 입출고 및 재고" width="100%">

**6페이지. 공통 기능**

<img src="docs/readme-previews/file-flow-page-06.png" alt="파일 흐름도 6페이지 - 공통 기능" width="100%">

**7페이지. 핵심 물류 업무**

<img src="docs/readme-previews/file-flow-page-07.png" alt="파일 흐름도 7페이지 - 핵심 물류 업무" width="100%">

</details>

<details>
<summary><strong>데이터베이스 구성도</strong></summary>

<img src="docs/readme-previews/database-schema.png" alt="Shoe Logistics 데이터베이스 구성도" width="100%">

</details>

<details>
<summary><strong>화면 흐름도</strong></summary>

<img src="docs/readme-previews/screen-flow.png" alt="Shoe Logistics 화면 흐름도" width="100%">

</details>

## 11. 프로젝트 구조

```text
Shoe_Logistics/
├── src/
│   └── main/
│       ├── java/
│       │   ├── common/             # DB 연결, 권한, 대시보드, 공통 유틸리티
│       │   ├── user/
│       │   │   ├── bean/            # 사용자·문의·활동 로그 Bean
│       │   │   └── dao/             # 사용자·권한·문의·로그 DAO
│       │   ├── masterdata/
│       │   │   ├── bean/            # 공급업체·창고·상품 Bean
│       │   │   └── dao/             # 기준정보 DAO
│       │   ├── purchase/
│       │   │   ├── bean/            # 발주 Bean
│       │   │   └── dao/             # 발주 및 상태 관리 DAO
│       │   ├── shipment/
│       │   │   ├── bean/            # 배송·업무 문제·알림 Bean
│       │   │   └── dao/             # 배송·문제·알림 DAO
│       │   └── inventory/
│       │       ├── bean/            # 재고·입고·입출고 Bean
│       │       └── dao/             # 재고·입출고 DAO
│       └── webapp/
│           ├── META-INF/            # Tomcat DataSource 설정 예시
│           ├── WEB-INF/             # web.xml 및 라이브러리
│           ├── assets/              # CSS, JavaScript
│           ├── common/              # 공통 레이아웃·대시보드
│           ├── user/                # 로그인·사용자·권한·문의·활동 로그
│           ├── masterdata/          # 공급업체·창고·상품 관리
│           ├── purchase/            # 발주·납품 일정
│           ├── shipment/            # 배송·업무 문제·알림
│           └── inventory/           # 입고·출고·재고·통계
├── sql/
│   ├── create_tables.sql            # 테이블·제약조건·시퀀스 생성
│   └── insert_data.sql              # 개발·테스트용 초기 데이터
└── docs/
    ├── readme-previews/             # README에서 펼쳐 보는 문서 미리보기 이미지
    ├── Shoe_Logistics_전체통합흐름도.pdf
    ├── Shoe_Logistics_파일흐름도.docx
    ├── 데이터베이스 구성도.png
    └── 화면 흐름도.drawio.pdf
```

---

<div align="center">

**SHOE_LOGISTICS**  
신발 물류 업무의 흐름을 하나로 연결하는 통합 관리 시스템

</div>
