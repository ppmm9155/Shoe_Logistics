-- 테스트 데이터 

-- 01. 사용자 (1: 관리자, 2: 공급업체, 3: 창고 관리자)
insert into users (user_id, user_pw, permission, status, created_at, last_login_at)
values ('admin01', 'TestOnly01!', 1, 'Y', sysdate-30, sysdate-1);
insert into users (user_id, user_pw, permission, status, created_at) values ('supplier01', 'TestOnly01!', 2, 'Y', sysdate-30);
insert into users (user_id, user_pw, permission, status, created_at) values ('supplier02', 'TestOnly01!', 2, 'Y', sysdate-30);
insert into users (user_id, user_pw, permission, status, created_at) values ('supplier03', 'TestOnly01!', 2, 'Y', sysdate-30);
insert into users (user_id, user_pw, permission, status, created_at) values ('warehouse01', 'TestOnly01!', 3, 'Y', sysdate-30);
insert into users (user_id, user_pw, permission, status, created_at) values ('warehouse02', 'TestOnly01!', 3, 'Y', sysdate-30);
insert into users (user_id, user_pw, permission, status, created_at) values ('warehouse03', 'TestOnly01!', 3, 'N', sysdate-30);

-- 02. 사용자 상세정보
insert into users_detail values ('admin01', '테스트 관리자', 'admin01@example.com', '000-0000-0001');
insert into users_detail values ('supplier01', '공급 담당자 A', 'supplier01@example.com', '000-0000-0002');
insert into users_detail values ('supplier02', '공급 담당자 B', 'supplier02@example.com', '000-0000-0003');
insert into users_detail values ('supplier03', '공급 담당자 C', 'supplier03@example.com', '000-0000-0004');
insert into users_detail values ('warehouse01', '창고 담당자 A', 'warehouse01@example.com', '000-0000-0005');
insert into users_detail values ('warehouse02', '창고 담당자 B', 'warehouse02@example.com', '000-0000-0006');
insert into users_detail values ('warehouse03', '비활성 창고 담당자', 'warehouse03@example.com', '000-0000-0007');

-- 03. 공급업체 (ID 1~3)
insert into suppliers (supply_id, supply_name, address, phone, email, contract_start_at, status)
values (suppliers_seq.nextval, '테스트 신발공급 A', '가상 주소 A', '000-1000-0001', 'supply-a@example.com', trunc(sysdate)-365, 'ACTIVE');
insert into suppliers (supply_id, supply_name, address, phone, email, contract_start_at, status)
values (suppliers_seq.nextval, '테스트 신발공급 B', '가상 주소 B', '000-1000-0002', 'supply-b@example.com', trunc(sysdate)-180, 'ACTIVE');
insert into suppliers (supply_id, supply_name, address, phone, contract_start_at, contract_end_at, status)
values (suppliers_seq.nextval, '테스트 종료업체 C', '가상 주소 C', '000-1000-0003', trunc(sysdate)-365, trunc(sysdate)-30, 'TERMINATED');

-- 04. 창고 (ID 1~3)
insert into storage values (storage_seq.nextval, '테스트 제1창고', '가상 창고 주소 A', '000-2000-0001', 'Y');
insert into storage values (storage_seq.nextval, '테스트 제2창고', '가상 창고 주소 B', '000-2000-0002', 'Y');
insert into storage values (storage_seq.nextval, '테스트 운영중지 창고', '가상 창고 주소 C', '000-2000-0003', 'N');

-- 05. 공급업체 담당자
insert into supply_manager values ('supplier01', 1);
insert into supply_manager values ('supplier02', 2);
insert into supply_manager values ('supplier03', 1);

-- 06. 창고 담당자
insert into storage_manager values ('warehouse01', 1);
insert into storage_manager values ('warehouse02', 2);
insert into storage_manager values ('warehouse03', 1);

-- 08. 상품 (ID 1~6)
insert into products values (products_seq.nextval, 1, '데일리 러닝화', 'TEST-A', 'RUN01', 260, 'BLACK', 'TEST-A-RUN01-260-BK', 45000, '러닝화 테스트 상품', 'Y');
insert into products values (products_seq.nextval, 1, '데일리 러닝화', 'TEST-A', 'RUN01', 270, 'BLACK', 'TEST-A-RUN01-270-BK', 45000, '사이즈 구분 테스트', 'Y');
insert into products values (products_seq.nextval, 1, '데일리 러닝화', 'TEST-A', 'RUN01', 260, 'WHITE', 'TEST-A-RUN01-260-WH', 45000, '색상 구분 테스트', 'Y');
insert into products values (products_seq.nextval, 2, '베이직 스니커즈', 'TEST-B', 'SNK01', 265, 'WHITE', 'TEST-B-SNK01-265-WH', 35000, '스니커즈 테스트 상품', 'Y');
insert into products values (products_seq.nextval, 2, '클래식 워킹화', 'TEST-B', 'WLK01', 270, 'GRAY', 'TEST-B-WLK01-270-GY', 40000, '워킹화 테스트 상품', 'Y');
insert into products values (products_seq.nextval, 2, '단종 테스트 상품', 'TEST-B', 'OLD01', 250, 'BLACK', 'TEST-B-OLD01-250-BK', 30000, '비활성 상품 테스트', 'N');

-- 09. 재고 (전 창고/상품 조합, 입고 100 - 출고 30 = 재고 70)
insert into inventory (storage_id, product_id, quantity, safety_stock, updated_at)
select s.storage_id, p.product_id,
       case when s.storage_id = 1 and p.product_id = 1 then 70 else 0 end,
       case when s.status = 'Y' and p.status = 'Y' then 20 else 0 end,
       case when s.storage_id = 1 and p.product_id = 1 then sysdate-1 else sysdate end
from storage s cross join products p;

-- 10. 발주 (ID 1~9, 상태별 테스트)
insert into purchase_orders (po_id, supply_id, storage_id, product_id, order_quantity, order_unit_price, request_user_id, order_status, requested_at)
values (purchase_orders_seq.nextval, 1, 1, 2, 40, 45000, 'warehouse01', 'REQUESTED', sysdate-1);
insert into purchase_orders (po_id, supply_id, storage_id, product_id, order_quantity, order_unit_price, request_user_id, approve_user_id, order_status, requested_at, approved_at, expected_at)
values (purchase_orders_seq.nextval, 2, 2, 4, 50, 35000, 'warehouse02', 'admin01', 'APPROVED', sysdate-3, sysdate-2, trunc(sysdate)+5);
insert into purchase_orders (po_id, supply_id, storage_id, product_id, order_quantity, order_unit_price, request_user_id, approve_user_id, order_status, requested_at, approved_at, expected_at)
values (purchase_orders_seq.nextval, 1, 1, 3, 30, 45000, 'warehouse01', 'admin01', 'PREPARING', sysdate-4, sysdate-3, trunc(sysdate)+3);
insert into purchase_orders (po_id, supply_id, storage_id, product_id, order_quantity, order_unit_price, request_user_id, approve_user_id, order_status, requested_at, approved_at, expected_at)
values (purchase_orders_seq.nextval, 2, 2, 5, 60, 40000, 'warehouse02', 'admin01', 'SHIPPED', sysdate-5, sysdate-4, trunc(sysdate)+2);
insert into purchase_orders (po_id, supply_id, storage_id, product_id, order_quantity, order_unit_price, request_user_id, approve_user_id, order_status, requested_at, approved_at, expected_at)
values (purchase_orders_seq.nextval, 1, 1, 1, 100, 45000, 'warehouse01', 'admin01', 'RECEIVED', sysdate-10, sysdate-9, trunc(sysdate)-3);
insert into purchase_orders (po_id, supply_id, storage_id, product_id, order_quantity, order_unit_price, request_user_id, order_status, requested_at, decision_reason)
values (purchase_orders_seq.nextval, 1, 1, 2, 200, 45000, 'warehouse01', 'REJECTED', sysdate-6, '테스트 예산 초과로 반려');
insert into purchase_orders (po_id, supply_id, storage_id, product_id, order_quantity, order_unit_price, request_user_id, approve_user_id, order_status, requested_at, approved_at, expected_at, decision_reason)
values (purchase_orders_seq.nextval, 2, 2, 4, 20, 35000, 'warehouse02', 'admin01', 'CANCELLED', sysdate-8, sysdate-7, trunc(sysdate)-2, '발송 전 일정 변경으로 취소');
insert into purchase_orders (po_id, supply_id, storage_id, product_id, order_quantity, order_unit_price, request_user_id, approve_user_id, order_status, requested_at, approved_at, expected_at)
values (purchase_orders_seq.nextval, 1, 1, 2, 25, 45000, 'warehouse01', 'admin01', 'SHIPPED', sysdate-5, sysdate-4, trunc(sysdate)+1);
insert into purchase_orders (po_id, supply_id, storage_id, product_id, order_quantity, order_unit_price, request_user_id, approve_user_id, order_status, requested_at, approved_at, expected_at)
values (purchase_orders_seq.nextval, 2, 2, 4, 35, 35000, 'warehouse02', 'admin01', 'SHIPPED', sysdate-8, sysdate-7, trunc(sysdate)-1);

-- 11. 배송 (수동 배송 테스트, API 필드는 NULL)
insert into shipments (shipment_id, po_id, shipment_status, registered_by, created_at)
values (shipments_seq.nextval, 3, 'READY', 'supplier01', sysdate-2);
insert into shipments (shipment_id, po_id, carrier_id, tracking_number, shipment_status, registered_by, created_at, shipped_at)
values (shipments_seq.nextval, 4, 'TEST-CARRIER', 'TEST-000004', 'SHIPPING', 'supplier02', sysdate-3, sysdate-2);
insert into shipments (shipment_id, po_id, carrier_id, tracking_number, shipment_status, registered_by, created_at, shipped_at, delivered_at)
values (shipments_seq.nextval, 5, 'TEST-CARRIER', 'TEST-000005', 'DELIVERED', 'supplier01', sysdate-8, sysdate-7, sysdate-4);
insert into shipments (shipment_id, po_id, shipment_status, registered_by, created_at, cancelled_at)
values (shipments_seq.nextval, 7, 'CANCELLED', 'supplier02', sysdate-6, sysdate-5);
insert into shipments (shipment_id, po_id, carrier_id, tracking_number, shipment_status, registered_by, created_at, shipped_at, delivered_at)
values (shipments_seq.nextval, 8, 'TEST-CARRIER', 'TEST-000008', 'DELIVERED', 'supplier03', sysdate-3, sysdate-2, sysdate-1);
insert into shipments (shipment_id, po_id, carrier_id, tracking_number, shipment_status, registered_by, created_at, shipped_at)
values (shipments_seq.nextval, 9, 'TEST-CARRIER', 'TEST-000009', 'PROBLEM', 'supplier02', sysdate-6, sysdate-5);

-- 12. 입출고 기록 (확정 입고 100개, 확정 출고 30개)
insert into stock_io (io_id, storage_id, product_id, po_id, user_id, io_type, quantity, reason, created_at)
values (stock_io_seq.nextval, 1, 1, 5, 'warehouse01', 'IN', 100, '발주 수량 검수 완료', sysdate-3);
insert into stock_io (io_id, storage_id, product_id, po_id, user_id, io_type, quantity, destination, reason, created_at)
values (stock_io_seq.nextval, 1, 1, null, 'warehouse01', 'OUT', 30, '가상 매장 A', '매장 납품', sysdate-1);

-- 13. 업무 문제 (ID 1~3)
insert into order_issues (issue_id, po_id, issue_type, title, reported_by, description, issue_status, detected_at)
values (order_issues_seq.nextval, 9, 'DELIVERY_PROBLEM', '배송 지연 확인 요청', 'supplier02', '운송 과정에 문제가 발생하여 배송이 지연됨', 'OPEN', sysdate-1);
insert into order_issues (issue_id, po_id, issue_type, title, reported_by, description, issue_status, detected_at)
values (order_issues_seq.nextval, 9, 'DELIVERY_DELAY', '납품 예정일 초과', null, '납품 예정일이 경과했으나 배송 완료되지 않음', 'IN_PROGRESS', sysdate);
insert into order_issues (issue_id, po_id, issue_type, title, reported_by, description, issue_status, detected_at, resolved_by, resolution, resolved_at)
values (order_issues_seq.nextval, 5, 'ORDER_PROBLEM', '납품 일정 확인', 'warehouse01', '예정일 확인 요청', 'RESOLVED', sysdate-6, 'admin01', '납품 일정 확인 완료', sysdate-5);

-- 14. 알림 (관리자와 관련 공급업체 및 창고 담당자)
insert into notifications (notification_id, user_id, issue_id, message, is_read, created_at)
values (notifications_seq.nextval, 'admin01', 1, '발주 9번 배송 문제가 등록되었습니다.', 'N', sysdate-1);
insert into notifications (notification_id, user_id, issue_id, message, is_read, created_at)
values (notifications_seq.nextval, 'supplier02', 1, '발주 9번 배송 문제가 등록되었습니다.', 'N', sysdate-1);
insert into notifications (notification_id, user_id, issue_id, message, is_read, created_at)
values (notifications_seq.nextval, 'warehouse02', 1, '발주 9번 배송 문제가 등록되었습니다.', 'N', sysdate-1);
insert into notifications (notification_id, user_id, issue_id, message, is_read, created_at)
values (notifications_seq.nextval, 'admin01', 2, '발주 9번 납품 예정일이 지났습니다.', 'N', sysdate);
insert into notifications (notification_id, user_id, issue_id, message, is_read, created_at)
values (notifications_seq.nextval, 'supplier02', 2, '발주 9번 납품 예정일이 지났습니다.', 'N', sysdate);
insert into notifications (notification_id, user_id, issue_id, message, is_read, created_at)
values (notifications_seq.nextval, 'warehouse02', 2, '발주 9번 납품 예정일이 지났습니다.', 'N', sysdate);
insert into notifications (notification_id, user_id, issue_id, message, is_read, created_at, read_at)
values (notifications_seq.nextval, 'warehouse01', 3, '발주 5번 일정 확인 요청이 등록되었습니다.', 'Y', sysdate-6, sysdate-4);
insert into notifications (notification_id, user_id, issue_id, message, is_read, created_at, read_at)
values (notifications_seq.nextval, 'admin01', 3, '발주 5번 일정 확인 요청이 등록되었습니다.', 'Y', sysdate-6, sysdate-5);
insert into notifications (notification_id, user_id, issue_id, message, is_read, created_at)
values (notifications_seq.nextval, 'supplier01', 3, '발주 5번 일정 확인 요청이 등록되었습니다.', 'N', sysdate-6);

-- 15. 문의사항
insert into inquiries (inquiry_id, user_id, title, content, status, created_at)
values (inquiries_seq.nextval, 'supplier01', '상품 등록 문의', '신규 상품 등록 절차를 확인하고 싶습니다.', 'PENDING', sysdate-1);
insert into inquiries (inquiry_id, user_id, title, content, status, created_at, answer, answered_by, answered_at)
values (inquiries_seq.nextval, 'warehouse02', '발주 조회 문의', '승인된 발주를 어디에서 확인하나요?', 'ANSWERED', sysdate-4, '발주 목록에서 승인 상태로 검색하면 됩니다.', 'admin01', sysdate-3);

-- 07. 사용자 활동 로그
insert into activity_logs (log_id, user_id, action, target_type, target_id, description, created_at)
values (activity_logs_seq.nextval, 'admin01', 'LOGIN', 'USER', 'admin01', '테스트 로그인 성공', sysdate-1);
insert into activity_logs (log_id, user_id, action, target_type, target_id, description, created_at)
values (activity_logs_seq.nextval, 'admin01', 'APPROVE', 'PURCHASE_ORDER', '5', '발주 승인 및 납품 예정일 설정', sysdate-9);
insert into activity_logs (log_id, user_id, action, target_type, target_id, description, created_at)
values (activity_logs_seq.nextval, 'admin01', 'REJECT', 'PURCHASE_ORDER', '6', '테스트 예산 초과로 반려', sysdate-5);
insert into activity_logs (log_id, user_id, action, target_type, target_id, description, created_at)
values (activity_logs_seq.nextval, 'admin01', 'CANCEL', 'PURCHASE_ORDER', '7', '발송 전 일정 변경으로 취소', sysdate-5);
insert into activity_logs (log_id, user_id, action, target_type, target_id, description, created_at)
values (activity_logs_seq.nextval, 'supplier01', 'SHIP', 'PURCHASE_ORDER', '5', '상품 100개 발송', sysdate-7);
insert into activity_logs (log_id, user_id, action, target_type, target_id, description, created_at)
values (activity_logs_seq.nextval, 'warehouse01', 'RECEIVE', 'PURCHASE_ORDER', '5', '입고 100개 확정', sysdate-3);
insert into activity_logs (log_id, user_id, action, target_type, target_id, description, created_at)
values (activity_logs_seq.nextval, 'warehouse01', 'STOCK_OUT', 'STOCK_IO', '2', '출고 30개 확정', sysdate-1);
insert into activity_logs (log_id, user_id, action, target_type, target_id, description, created_at)
values (activity_logs_seq.nextval, 'admin01', 'RESOLVE', 'ORDER_ISSUE', '3', '납품 일정 문제 해결', sysdate-5);

-- 초기 데이터 확정
commit;

-- 상태 및 재고 확인
select permission, status, count(*) as user_count from users group by permission, status order by permission, status;
select order_status, count(*) as order_count from purchase_orders group by order_status order by order_status;
select shipment_status, count(*) as shipment_count from shipments group by shipment_status order by shipment_status;
select storage_id, product_id, quantity, safety_stock from inventory where storage_id = 1 and product_id = 1;
select io_type, sum(quantity) as total_quantity from stock_io group by io_type order by io_type;
