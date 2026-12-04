-- 신발 물류관리 시스템 테이블 생성 (1회 실행)

-- 01. 사용자
create table users (
    user_id varchar2(15) primary key,
    user_pw varchar2(15) not null,
    permission number(1) not null
        check (permission in (1, 2, 3)),
    status char(1) default 'Y' not null
        check (status in ('Y', 'N')),
    created_at date default sysdate not null,
    last_login_at date
);

-- 02. 사용자 상세정보
create table users_detail (
    user_id varchar2(15) primary key
        references users(user_id),
    name varchar2(90) not null,
    email varchar2(254) not null,
    phone varchar2(20) not null
);

-- 03. 공급업체
create table suppliers (
    supply_id number(10) primary key,
    supply_name varchar2(300) not null,
    address varchar2(750) not null,
    phone varchar2(20) not null,
    email varchar2(254),
    contract_start_at date not null,
    contract_end_at date,
    status varchar2(15) default 'ACTIVE' not null
        check (status in ('ACTIVE', 'TERMINATED')),
    check (contract_end_at >= contract_start_at)
);

-- 04. 창고
create table storage (
    storage_id number(10) primary key,
    storage_name varchar2(300) not null,
    address varchar2(750) not null,
    phone varchar2(20),
    status char(1) default 'Y' not null
        check (status in ('Y', 'N'))
);

-- 05. 공급업체 담당자
create table supply_manager (
    user_id varchar2(15) primary key
        references users(user_id),
    supply_id number(10) not null
        references suppliers(supply_id)
);

-- 06. 창고 담당자
create table storage_manager (
    user_id varchar2(15) primary key
        references users(user_id),
    storage_id number(10) not null
        references storage(storage_id)
);

-- 07. 사용자 활동 로그
create table activity_logs (
    log_id number(10) primary key,
    user_id varchar2(15) not null
        references users(user_id),
    action varchar2(40) not null,
    target_type varchar2(40),
    target_id varchar2(50),
    description varchar2(1500),
    created_at date default sysdate not null
);

-- 08. 상품
create table products (
    product_id number(10) primary key,
    supply_id number(10) not null
        references suppliers(supply_id),
    product_name varchar2(300) not null,
    brand varchar2(180) not null,
    model_code varchar2(50) not null,
    shoe_size number(5,1) not null check (shoe_size > 0),
    color varchar2(150) not null,
    sku_code varchar2(60) not null unique,
    supply_price number(12) check (supply_price >= 0),
    description varchar2(1500),
    status char(1) default 'Y' not null
        check (status in ('Y', 'N')),
    unique (brand, model_code, shoe_size, color)
);

-- 09. 재고
create table inventory (
    storage_id number(10) not null
        references storage(storage_id),
    product_id number(10) not null
        references products(product_id),
    quantity number(10) default 0 not null
        check (quantity >= 0),
    safety_stock number(10) default 0 not null
        check (safety_stock >= 0),
    updated_at date default sysdate not null,
    primary key (storage_id, product_id)
);

-- 10. 발주
create table purchase_orders (
    po_id number(10) primary key,
    supply_id number(10) not null
        references suppliers(supply_id),
    storage_id number(10) not null
        references storage(storage_id),
    product_id number(10) not null
        references products(product_id),
    order_quantity number(10) not null check (order_quantity > 0),
    order_unit_price number(12) check (order_unit_price >= 0),
    request_user_id varchar2(15) not null
        references users(user_id),
    approve_user_id varchar2(15) references users(user_id),
    order_status varchar2(15) default 'REQUESTED' not null
        check (order_status in ('REQUESTED', 'APPROVED', 'PREPARING',
            'SHIPPED', 'RECEIVED', 'REJECTED', 'CANCELLED')),
    requested_at date default sysdate not null,
    approved_at date,
    expected_at date,
    decision_reason varchar2(1500)
);

-- 11. 배송
create table shipments (
    shipment_id number(10) primary key,
    po_id number(10) not null
        references purchase_orders(po_id),
    carrier_id varchar2(100),
    tracking_number varchar2(100),
    shipment_status varchar2(20) default 'READY' not null
        check (shipment_status in
            ('READY', 'SHIPPING', 'DELIVERED', 'PROBLEM', 'CANCELLED')),
    registered_by varchar2(15) not null
        references users(user_id),
    created_at date default sysdate not null,
    shipped_at date,
    delivered_at date,
    last_checked_at date,
    api_status varchar2(100),
    cancelled_at date,
    unique (carrier_id, tracking_number)
);

-- 12. 입출고 기록
create table stock_io (
    io_id number(10) primary key,
    storage_id number(10) not null
        references storage(storage_id),
    product_id number(10) not null
        references products(product_id),
    po_id number(10) unique references purchase_orders(po_id),
    user_id varchar2(15) not null
        references users(user_id),
    io_type varchar2(10) not null check (io_type in ('IN', 'OUT')),
    quantity number(10) not null check (quantity > 0),
    destination varchar2(750),
    reason varchar2(750),
    created_at date default sysdate not null,
    check ((io_type = 'IN' and po_id is not null)
        or (io_type = 'OUT' and po_id is null))
);

-- 13. 업무 문제
create table order_issues (
    issue_id number(10) primary key,
    po_id number(10) not null
        references purchase_orders(po_id),
    issue_type varchar2(30) not null
        check (issue_type in ('ORDER_PROBLEM', 'DELIVERY_PROBLEM',
            'DELIVERY_DELAY', 'RECEIPT_MISMATCH')),
    title varchar2(300) not null,
    reported_by varchar2(15) references users(user_id),
    description varchar2(3000) not null,
    issue_status varchar2(15) default 'OPEN' not null
        check (issue_status in ('OPEN', 'IN_PROGRESS', 'RESOLVED')),
    detected_at date default sysdate not null,
    resolved_by varchar2(15)
        references users(user_id),
    resolution varchar2(3000),
    resolved_at date
);

-- 14. 알림
create table notifications (
    notification_id number(10) primary key,
    user_id varchar2(15) not null
        references users(user_id),
    issue_id number(10) not null
        references order_issues(issue_id),
    message varchar2(1500) not null,
    is_read char(1) default 'N' not null
        check (is_read in ('Y', 'N')),
    created_at date default sysdate not null,
    read_at date,
    unique (user_id, issue_id)
);

-- 15. 문의사항
create table inquiries (
    inquiry_id number(10) primary key,
    user_id varchar2(15) not null
        references users(user_id),
    title varchar2(300) not null,
    content varchar2(3000) not null,
    status varchar2(15) default 'PENDING' not null
        check (status in ('PENDING', 'ANSWERED')),
    created_at date default sysdate not null,
    answer varchar2(3000),
    answered_by varchar2(15) references users(user_id),
    answered_at date
);

-- 숫자형 기본키 시퀀스
create sequence suppliers_seq start with 1 increment by 1 nocycle;
create sequence storage_seq start with 1 increment by 1 nocycle;
create sequence activity_logs_seq start with 1 increment by 1 nocycle;
create sequence products_seq start with 1 increment by 1 nocycle;
create sequence purchase_orders_seq start with 1 increment by 1 nocycle;
create sequence shipments_seq start with 1 increment by 1 nocycle;
create sequence stock_io_seq start with 1 increment by 1 nocycle;
create sequence order_issues_seq start with 1 increment by 1 nocycle;
create sequence notifications_seq start with 1 increment by 1 nocycle;
create sequence inquiries_seq start with 1 increment by 1 nocycle;

-- 생성 결과 확인
select table_name from user_tables order by table_name;
select sequence_name from user_sequences order by sequence_name;
