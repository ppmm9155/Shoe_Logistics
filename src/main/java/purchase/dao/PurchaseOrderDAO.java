package purchase.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.Map;

import common.DBConnection;
import purchase.bean.PurchaseOrderBean;

public class PurchaseOrderDAO {

    private static final PurchaseOrderDAO instance = new PurchaseOrderDAO();

    private PurchaseOrderDAO() {
    }

    public static PurchaseOrderDAO getInstance() {
        return instance;
    }

    // 1. 발주 요청
    // 성공 1, 권한 없음 -2, 상품 없음 또는 비활성 -3, 공급업체 비활성 -4, 실패 -1
    public int insertOrder(PurchaseOrderBean ob, String user_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        int cnt = -1;
        int permission = 0;

        long storage_id = 0;
        long supply_id = 0;

        Long order_unit_price = null;

        boolean oldAutoCommit = true;

        if (ob == null || ob.getProduct_id() <= 0
                || ob.getOrder_quantity() <= 0
                || user_id == null || user_id.trim().equals("")) {
            return -1;
        }

        try {
            conn = DBConnection.getInstance().getConnection();

            oldAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);

            // 로그인 사용자 권한 확인
            permission = getActivePermission(conn, user_id);

            if (permission != 3) {
                conn.rollback();
                return -2;
            }

            // 담당 창고 확인
            storage_id = getManagerStorageId(conn, user_id);

            if (storage_id <= 0 || !isActiveStorage(conn, storage_id)) {
                conn.rollback();
                return -2;
            }

            // 상품 및 공급업체 정보 확인
            String sql = "select supply_id, supply_price, status "
                    + "from products where product_id=? for update";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, ob.getProduct_id());

            rs = pstmt.executeQuery();

            String productStatus = null;

            if (rs.next()) {
                supply_id = rs.getLong("supply_id");

                long price = rs.getLong("supply_price");

                order_unit_price = rs.wasNull()
                        ? null : Long.valueOf(price);

                productStatus = rs.getString("status");
            }

            rs.close();
            rs = null;
            pstmt.close();
            pstmt = null;

            if (supply_id <= 0 || !"Y".equals(productStatus)) {
                conn.rollback();
                return -3;
            }

            // 신규 발주 시 공급업체 상태 및 계약 기간 확인
            if (!isSupplierContractValidForNewOrder(conn, supply_id)) {
                conn.rollback();
                return -4;
            }

            // 발주 요청 저장
            sql = "insert into purchase_orders "
                    + "(po_id, supply_id, storage_id, product_id, order_quantity, "
                    + "order_unit_price, request_user_id, order_status, requested_at) "
                    + "values(purchase_orders_seq.nextval, ?, ?, ?, ?, ?, ?, 'REQUESTED', sysdate)";

            pstmt = conn.prepareStatement(sql);

            pstmt.setLong(1, supply_id);
            pstmt.setLong(2, storage_id);
            pstmt.setLong(3, ob.getProduct_id());
            pstmt.setLong(4, ob.getOrder_quantity());

            if (order_unit_price == null) {
                pstmt.setNull(5, Types.NUMERIC);
            } else {
                pstmt.setLong(5, order_unit_price.longValue());
            }

            pstmt.setString(6, user_id);

            cnt = pstmt.executeUpdate();

            if (cnt == 1) {
                conn.commit();
            } else {
                conn.rollback();
                cnt = 0;
            }

        }catch (SQLException e) {
            e.printStackTrace();

            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

            cnt = -1;

        }finally {
            close(rs, pstmt, conn, oldAutoCommit);
        }

        return cnt;
    }

    // 기존 5개 매개변수 호출 방식 유지
    public ArrayList<PurchaseOrderBean> getOrderList(
            String user_id, String keyword, String status,
            String startDate, String endDate) {

        return getOrderList(
            user_id, keyword, status, startDate, endDate,
            null, null, null, false, false
        );
    }

    // 공급업체별 거래 이력 조회용
    public ArrayList<PurchaseOrderBean> getOrderList(
            String user_id, String keyword, String status,
            String startDate, String endDate, Long filterSupplyId) {

        return getOrderList(
            user_id, keyword, status, startDate, endDate,
            filterSupplyId, null, null, false, false
        );
    }

    // 납품 일정 조회용 (develop 기능 유지)
    public ArrayList<PurchaseOrderBean> getOrderList(
            String user_id, String keyword, String status,
            String startDate, String endDate,
            String expectedStartDate, String expectedEndDate,
            boolean delayedOnly, boolean scheduleSort) {

        return getOrderList(
            user_id, keyword, status, startDate, endDate,
            null, expectedStartDate, expectedEndDate,
            delayedOnly, scheduleSort
        );
    }

    // 통합 발주 목록 조회
    public ArrayList<PurchaseOrderBean> getOrderList(
            String user_id, String keyword, String status,
            String startDate, String endDate,
            Long filterSupplyId,
            String expectedStartDate, String expectedEndDate,
            boolean delayedOnly, boolean scheduleSort) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<PurchaseOrderBean> lists =
            new ArrayList<PurchaseOrderBean>();

        if (user_id == null || user_id.trim().equals("")) {
            return lists;
        }

        try {
            conn = DBConnection.getInstance().getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("select po.po_id, po.supply_id, po.storage_id, po.product_id, ");
            sql.append("po.order_quantity, po.order_unit_price, po.request_user_id, ");
            sql.append("po.approve_user_id, po.order_status, po.requested_at, ");
            sql.append("po.approved_at, po.expected_at, po.decision_reason ");
            sql.append("from purchase_orders po ");

            // 로그인 사용자 권한 및 소속에 따른 조회 범위 제한
            sql.append("where exists (select 1 from users u ");
            sql.append("where u.user_id=? and u.status='Y' and (");
            sql.append("u.permission=1 ");
            sql.append("or (u.permission=2 and exists ");
            sql.append("(select 1 from supply_manager sm ");
            sql.append("where sm.user_id=u.user_id and sm.supply_id=po.supply_id)) ");
            sql.append("or (u.permission=3 and exists ");
            sql.append("(select 1 from storage_manager stm ");
            sql.append("where stm.user_id=u.user_id and stm.storage_id=po.storage_id)))) ");

            // 발주번호, 상품명, SKU, 공급업체, 창고 검색
            if (keyword != null && !keyword.trim().equals("")) {
                sql.append("and (to_char(po.po_id) like ? ");
                sql.append("or exists (select 1 from products p ");
                sql.append("where p.product_id=po.product_id and ");
                sql.append("(upper(p.product_name) like upper(?) ");
                sql.append("or upper(p.sku_code) like upper(?))) ");
                sql.append("or exists (select 1 from suppliers su ");
                sql.append("where su.supply_id=po.supply_id ");
                sql.append("and upper(su.supply_name) like upper(?)) ");
                sql.append("or exists (select 1 from storage st ");
                sql.append("where st.storage_id=po.storage_id ");
                sql.append("and upper(st.storage_name) like upper(?))) ");
            }

            // 상태 검색 및 배송 처리 대기 조회 (#41 반영)
            if ("DELIVERY_PENDING".equals(status)) {
                sql.append("and po.order_status in ('APPROVED', 'PREPARING') ");
            } else if (status != null && !status.trim().equals("")) {
                sql.append("and po.order_status=? ");
            }

            // 요청일 검색
            if (isDateFormat(startDate)) {
                sql.append("and po.requested_at >= to_date(?, 'YYYY-MM-DD') ");
            }

            if (isDateFormat(endDate)) {
                sql.append("and po.requested_at < to_date(?, 'YYYY-MM-DD') + 1 ");
            }

            // 관리자의 특정 공급업체 거래 이력 조회
            if (filterSupplyId != null && filterSupplyId.longValue() > 0) {
                sql.append("and po.supply_id=? ");
            }

            // 납품 예정일 검색
            if (isDateFormat(expectedStartDate)) {
                sql.append("and po.expected_at >= to_date(?, 'YYYY-MM-DD') ");
            }

            if (isDateFormat(expectedEndDate)) {
                sql.append("and po.expected_at < to_date(?, 'YYYY-MM-DD') + 1 ");
            }

            // 납품 예정일이 지난 발주만 조회
            if (delayedOnly) {
                sql.append("and po.expected_at is not null ");
                sql.append("and trunc(po.expected_at) < trunc(sysdate) ");
                sql.append("and po.order_status in ('APPROVED', 'PREPARING', 'SHIPPED') ");
                // 업무 문제 자동 감지와 동일한 지연 기준 (도착 및 재배송 철회 건 제외)
                sql.append("and not exists (select 1 from shipments s where s.po_id = po.po_id ");
                sql.append("and s.shipment_status = 'DELIVERED' and s.cancelled_at is null) ");
                sql.append("and not exists (select 1 from shipments h join activity_logs w on w.target_type = 'SHIPMENT' and w.target_id = to_char(h.shipment_id) where h.po_id = po.po_id and h.shipment_status = 'CANCELLED' and h.shipment_id = (select max(h2.shipment_id) from shipments h2 where h2.po_id = h.po_id) and w.action = 'REDELIVERY_WITHDRAW' and not exists (select 1 from activity_logs a where a.target_type = 'SHIPMENT' and a.target_id = w.target_id and a.action = 'REDELIVERY' and a.log_id > w.log_id)) ");
            }

            // 정렬 조건
            if (scheduleSort) {
                sql.append("order by case when po.expected_at is null then 1 else 0 end, ");
                sql.append("po.expected_at asc, po.po_id desc");
            } else {
                sql.append("order by po.requested_at desc, po.po_id desc");
            }

            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;
            pstmt.setString(idx++, user_id);

            if (keyword != null && !keyword.trim().equals("")) {
                String kw = "%" + keyword.trim() + "%";

                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
            }

            // DELIVERY_PENDING은 SQL에 직접 조건을 지정하므로
            // PreparedStatement 파라미터를 추가하지 않음 (#41 반영)
            if (status != null && !status.trim().equals("")
                    && !"DELIVERY_PENDING".equals(status)) {
                pstmt.setString(idx++, status.trim());
            }

            if (isDateFormat(startDate)) {
                pstmt.setString(idx++, startDate);
            }

            if (isDateFormat(endDate)) {
                pstmt.setString(idx++, endDate);
            }

            if (filterSupplyId != null && filterSupplyId.longValue() > 0) {
                pstmt.setLong(idx++, filterSupplyId.longValue());
            }

            if (isDateFormat(expectedStartDate)) {
                pstmt.setString(idx++, expectedStartDate);
            }

            if (isDateFormat(expectedEndDate)) {
                pstmt.setString(idx++, expectedEndDate);
            }

            rs = pstmt.executeQuery();

            while (rs.next()) {
                lists.add(makeOrderBean(rs));
            }

        } catch (SQLException e) {
            e.printStackTrace();
            lists.clear();

        }finally {
            close(rs, pstmt, conn);
        }

        return lists;
    }

    // 통합 발주 목록 조회
    public int getOrderCount(
            String user_id, String keyword, String status,
            String startDate, String endDate,
            Long filterSupplyId,
            String expectedStartDate, String expectedEndDate,
            boolean delayedOnly) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        int count = -1;

        if (user_id == null || user_id.trim().equals("")) {
            return 0;
        }

        try {
            conn = DBConnection.getInstance().getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("select count(*) as cnt from purchase_orders po ");

            // 로그인 사용자 권한 및 소속에 따른 조회 범위 제한
            sql.append("where exists (select 1 from users u ");
            sql.append("where u.user_id=? and u.status='Y' and (");
            sql.append("u.permission=1 ");
            sql.append("or (u.permission=2 and exists ");
            sql.append("(select 1 from supply_manager sm ");
            sql.append("where sm.user_id=u.user_id and sm.supply_id=po.supply_id)) ");
            sql.append("or (u.permission=3 and exists ");
            sql.append("(select 1 from storage_manager stm ");
            sql.append("where stm.user_id=u.user_id and stm.storage_id=po.storage_id)))) ");

            // 발주번호, 상품명, SKU, 공급업체, 창고 검색
            if (keyword != null && !keyword.trim().equals("")) {
                sql.append("and (to_char(po.po_id) like ? ");
                sql.append("or exists (select 1 from products p ");
                sql.append("where p.product_id=po.product_id and ");
                sql.append("(upper(p.product_name) like upper(?) ");
                sql.append("or upper(p.sku_code) like upper(?))) ");
                sql.append("or exists (select 1 from suppliers su ");
                sql.append("where su.supply_id=po.supply_id ");
                sql.append("and upper(su.supply_name) like upper(?)) ");
                sql.append("or exists (select 1 from storage st ");
                sql.append("where st.storage_id=po.storage_id ");
                sql.append("and upper(st.storage_name) like upper(?))) ");
            }

            // 상태 검색 및 배송 처리 대기 조회 (#41 반영)
            if ("DELIVERY_PENDING".equals(status)) {
                sql.append("and po.order_status in ('APPROVED', 'PREPARING') ");
            } else if (status != null && !status.trim().equals("")) {
                sql.append("and po.order_status=? ");
            }

            // 요청일 검색
            if (isDateFormat(startDate)) {
                sql.append("and po.requested_at >= to_date(?, 'YYYY-MM-DD') ");
            }

            if (isDateFormat(endDate)) {
                sql.append("and po.requested_at < to_date(?, 'YYYY-MM-DD') + 1 ");
            }

            // 관리자의 특정 공급업체 거래 이력 조회
            if (filterSupplyId != null && filterSupplyId.longValue() > 0) {
                sql.append("and po.supply_id=? ");
            }

            // 납품 예정일 검색
            if (isDateFormat(expectedStartDate)) {
                sql.append("and po.expected_at >= to_date(?, 'YYYY-MM-DD') ");
            }

            if (isDateFormat(expectedEndDate)) {
                sql.append("and po.expected_at < to_date(?, 'YYYY-MM-DD') + 1 ");
            }

            // 납품 예정일이 지난 발주만 조회
            if (delayedOnly) {
                sql.append("and po.expected_at is not null ");
                sql.append("and trunc(po.expected_at) < trunc(sysdate) ");
                sql.append("and po.order_status in ('APPROVED', 'PREPARING', 'SHIPPED') ");
                // 업무 문제 자동 감지와 동일한 지연 기준 (도착 및 재배송 철회 건 제외)
                sql.append("and not exists (select 1 from shipments s where s.po_id = po.po_id ");
                sql.append("and s.shipment_status = 'DELIVERED' and s.cancelled_at is null) ");
                sql.append("and not exists (select 1 from shipments h join activity_logs w on w.target_type = 'SHIPMENT' and w.target_id = to_char(h.shipment_id) where h.po_id = po.po_id and h.shipment_status = 'CANCELLED' and h.shipment_id = (select max(h2.shipment_id) from shipments h2 where h2.po_id = h.po_id) and w.action = 'REDELIVERY_WITHDRAW' and not exists (select 1 from activity_logs a where a.target_type = 'SHIPMENT' and a.target_id = w.target_id and a.action = 'REDELIVERY' and a.log_id > w.log_id)) ");
            }

            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;
            pstmt.setString(idx++, user_id);

            if (keyword != null && !keyword.trim().equals("")) {
                String kw = "%" + keyword.trim() + "%";

                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
            }

            // DELIVERY_PENDING은 SQL에 직접 조건을 지정하므로
            // PreparedStatement 파라미터를 추가하지 않음 (#41 반영)
            if (status != null && !status.trim().equals("")
                    && !"DELIVERY_PENDING".equals(status)) {
                pstmt.setString(idx++, status.trim());
            }

            if (isDateFormat(startDate)) {
                pstmt.setString(idx++, startDate);
            }

            if (isDateFormat(endDate)) {
                pstmt.setString(idx++, endDate);
            }

            if (filterSupplyId != null && filterSupplyId.longValue() > 0) {
                pstmt.setLong(idx++, filterSupplyId.longValue());
            }

            if (isDateFormat(expectedStartDate)) {
                pstmt.setString(idx++, expectedStartDate);
            }

            if (isDateFormat(expectedEndDate)) {
                pstmt.setString(idx++, expectedEndDate);
            }

            rs = pstmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt("cnt");
            }

        }catch (SQLException e) {
            e.printStackTrace();
            return -1;

        }finally {
        	//이렇게도 할수있네
            close(rs, pstmt, conn);
        }

        return count;
    }

    // 통합 발주 목록 조회
    public ArrayList<PurchaseOrderBean> getOrderList(
            String user_id, String keyword, String status,
            String startDate, String endDate,
            Long filterSupplyId,
            String expectedStartDate, String expectedEndDate,
            boolean delayedOnly, boolean scheduleSort, int startRow, int endRow) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<PurchaseOrderBean> lists =
            new ArrayList<PurchaseOrderBean>();

        if (user_id == null || user_id.trim().equals("")) {
            return lists;
        }

        try {
            conn = DBConnection.getInstance().getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("select po.po_id, po.supply_id, po.storage_id, po.product_id, ");
            sql.append("po.order_quantity, po.order_unit_price, po.request_user_id, ");
            sql.append("po.approve_user_id, po.order_status, po.requested_at, ");
            sql.append("po.approved_at, po.expected_at, po.decision_reason ");
            sql.append("from purchase_orders po ");

            // 로그인 사용자 권한 및 소속에 따른 조회 범위 제한
            sql.append("where exists (select 1 from users u ");
            sql.append("where u.user_id=? and u.status='Y' and (");
            sql.append("u.permission=1 ");
            sql.append("or (u.permission=2 and exists ");
            sql.append("(select 1 from supply_manager sm ");
            sql.append("where sm.user_id=u.user_id and sm.supply_id=po.supply_id)) ");
            sql.append("or (u.permission=3 and exists ");
            sql.append("(select 1 from storage_manager stm ");
            sql.append("where stm.user_id=u.user_id and stm.storage_id=po.storage_id)))) ");

            // 발주번호, 상품명, SKU, 공급업체, 창고 검색
            if (keyword != null && !keyword.trim().equals("")) {
                sql.append("and (to_char(po.po_id) like ? ");
                sql.append("or exists (select 1 from products p ");
                sql.append("where p.product_id=po.product_id and ");
                sql.append("(upper(p.product_name) like upper(?) ");
                sql.append("or upper(p.sku_code) like upper(?))) ");
                sql.append("or exists (select 1 from suppliers su ");
                sql.append("where su.supply_id=po.supply_id ");
                sql.append("and upper(su.supply_name) like upper(?)) ");
                sql.append("or exists (select 1 from storage st ");
                sql.append("where st.storage_id=po.storage_id ");
                sql.append("and upper(st.storage_name) like upper(?))) ");
            }

            // 상태 검색 및 배송 처리 대기 조회 (#41 반영)
            if ("DELIVERY_PENDING".equals(status)) {
                sql.append("and po.order_status in ('APPROVED', 'PREPARING') ");
            } else if (status != null && !status.trim().equals("")) {
                sql.append("and po.order_status=? ");
            }

            // 요청일 검색
            if (isDateFormat(startDate)) {
                sql.append("and po.requested_at >= to_date(?, 'YYYY-MM-DD') ");
            }

            if (isDateFormat(endDate)) {
                sql.append("and po.requested_at < to_date(?, 'YYYY-MM-DD') + 1 ");
            }

            // 관리자의 특정 공급업체 거래 이력 조회
            if (filterSupplyId != null && filterSupplyId.longValue() > 0) {
                sql.append("and po.supply_id=? ");
            }

            // 납품 예정일 검색
            if (isDateFormat(expectedStartDate)) {
                sql.append("and po.expected_at >= to_date(?, 'YYYY-MM-DD') ");
            }

            if (isDateFormat(expectedEndDate)) {
                sql.append("and po.expected_at < to_date(?, 'YYYY-MM-DD') + 1 ");
            }

            // 납품 예정일이 지난 발주만 조회
            if (delayedOnly) {
                sql.append("and po.expected_at is not null ");
                sql.append("and trunc(po.expected_at) < trunc(sysdate) ");
                sql.append("and po.order_status in ('APPROVED', 'PREPARING', 'SHIPPED') ");
                // 업무 문제 자동 감지와 동일한 지연 기준 (도착 및 재배송 철회 건 제외)
                sql.append("and not exists (select 1 from shipments s where s.po_id = po.po_id ");
                sql.append("and s.shipment_status = 'DELIVERED' and s.cancelled_at is null) ");
                sql.append("and not exists (select 1 from shipments h join activity_logs w on w.target_type = 'SHIPMENT' and w.target_id = to_char(h.shipment_id) where h.po_id = po.po_id and h.shipment_status = 'CANCELLED' and h.shipment_id = (select max(h2.shipment_id) from shipments h2 where h2.po_id = h.po_id) and w.action = 'REDELIVERY_WITHDRAW' and not exists (select 1 from activity_logs a where a.target_type = 'SHIPMENT' and a.target_id = w.target_id and a.action = 'REDELIVERY' and a.log_id > w.log_id)) ");
            }

            // 정렬 조건
            if (scheduleSort) {
                sql.append("order by case when po.expected_at is null then 1 else 0 end, ");
                sql.append("po.expected_at asc, po.po_id desc");
            } else {
                sql.append("order by po.requested_at desc, po.po_id desc");
            }

            pstmt = conn.prepareStatement("select * from (select rownum as rank, t.* from ("
                + sql.toString() + ") t) where rank between ? and ? order by rank");

            int idx = 1;
            pstmt.setString(idx++, user_id);

            if (keyword != null && !keyword.trim().equals("")) {
                String kw = "%" + keyword.trim() + "%";

                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
            }

            // DELIVERY_PENDING은 SQL에 직접 조건을 지정하므로
            // PreparedStatement 파라미터를 추가하지 않음 (#41 반영)
            if (status != null && !status.trim().equals("")
                    && !"DELIVERY_PENDING".equals(status)) {
                pstmt.setString(idx++, status.trim());
            }

            if (isDateFormat(startDate)) {
                pstmt.setString(idx++, startDate);
            }

            if (isDateFormat(endDate)) {
                pstmt.setString(idx++, endDate);
            }

            if (filterSupplyId != null && filterSupplyId.longValue() > 0) {
                pstmt.setLong(idx++, filterSupplyId.longValue());
            }

            if (isDateFormat(expectedStartDate)) {
                pstmt.setString(idx++, expectedStartDate);
            }

            if (isDateFormat(expectedEndDate)) {
                pstmt.setString(idx++, expectedEndDate);
            }

            pstmt.setInt(idx++, startRow);
            pstmt.setInt(idx, endRow);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                lists.add(makeOrderBean(rs));
            }

        }catch (SQLException e) {
            e.printStackTrace();
            return null;

        }finally {
            close(rs, pstmt, conn);
        }

        return lists;
    }

    // 상태별 발주 건수 조회
    // 관리자 전체 / 공급업체 소속 / 창고 관리자 담당 창고
    public Map<String, Integer> getOrderStatusCounts(String user_id) {
        return getOrderStatusCounts(user_id, null);
    }

    // 특정 공급업체 거래 이력 화면에서는 해당 업체의 상태별 건수만 집계
    public Map<String, Integer> getOrderStatusCounts(
            String user_id, Long filterSupplyId) {

        Map<String, Integer> counts =
            new LinkedHashMap<String, Integer>();

        counts.put("ALL", 0);
        counts.put("REQUESTED", 0);
        counts.put("APPROVED", 0);
        counts.put("PREPARING", 0);
        counts.put("SHIPPED", 0);
        counts.put("RECEIVED", 0);
        counts.put("REJECTED", 0);
        counts.put("CANCELLED", 0);

        if (user_id == null || user_id.trim().equals("")) {
            return counts;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getInstance().getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("select po.order_status, count(*) as cnt ");
            sql.append("from purchase_orders po ");
            sql.append("where exists (select 1 from users u ");
            sql.append("where u.user_id=? and u.status='Y' and (");
            sql.append("u.permission=1 ");
            sql.append("or (u.permission=2 and exists ");
            sql.append("(select 1 from supply_manager sm ");
            sql.append("where sm.user_id=u.user_id and sm.supply_id=po.supply_id)) ");
            sql.append("or (u.permission=3 and exists ");
            sql.append("(select 1 from storage_manager stm ");
            sql.append("where stm.user_id=u.user_id and stm.storage_id=po.storage_id)))) ");

            if (filterSupplyId != null && filterSupplyId.longValue() > 0) {
                sql.append("and po.supply_id=? ");
            }

            sql.append("group by po.order_status");

            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;
            pstmt.setString(idx++, user_id);

            if (filterSupplyId != null && filterSupplyId.longValue() > 0) {
                pstmt.setLong(idx++, filterSupplyId.longValue());
            }

            rs = pstmt.executeQuery();

            int total = 0;

            while (rs.next()) {
                String st = rs.getString("order_status");
                int c = rs.getInt("cnt");

                if (st != null && counts.containsKey(st)) {
                    counts.put(st, c);
                }

                total += c;
            }

            counts.put("ALL", total);

        } catch (SQLException e) {
            e.printStackTrace();

        }finally {
            close(rs, pstmt, conn);
        }

        return counts;
    }

    // 3. 발주 상세 조회
    public PurchaseOrderBean getOrderDetail(long po_id, String user_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        PurchaseOrderBean ob = null;

        if (po_id <= 0 || user_id == null || user_id.trim().equals("")) {
            return null;
        }

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "select po.po_id, po.supply_id, po.storage_id, "
                    + "po.product_id, po.order_quantity, po.order_unit_price, "
                    + "po.request_user_id, po.approve_user_id, po.order_status, "
                    + "po.requested_at, po.approved_at, po.expected_at, po.decision_reason "
                    + "from purchase_orders po "
                    + "where po.po_id=? "
                    + "and exists (select 1 from users u "
                    + "where u.user_id=? and u.status='Y' and ("
                    + "u.permission=1 "
                    + "or (u.permission=2 and exists "
                    + "(select 1 from supply_manager sm "
                    + "where sm.user_id=u.user_id and sm.supply_id=po.supply_id)) "
                    + "or (u.permission=3 and exists "
                    + "(select 1 from storage_manager stm "
                    + "where stm.user_id=u.user_id and stm.storage_id=po.storage_id))))";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            pstmt.setString(2, user_id);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                ob = makeOrderBean(rs);
            }

        } catch (SQLException e) {
            e.printStackTrace();

        }finally {
            close(rs, pstmt, conn);
        }

        return ob;
    }

    // [화면·조건 통일 보조] 취소되지 않은 유효 배송 존재 여부
    // READY, SHIPPING, DELIVERED, PROBLEM
    public boolean hasActiveShipment(long po_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "select 1 from shipments "
                    + "where po_id=? and shipment_status <> 'CANCELLED'";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            rs = pstmt.executeQuery();

            return rs.next();

        } catch (SQLException e) {
            e.printStackTrace();
            return true; // 오류 시 안전하게 차단

        }finally {
            close(rs, pstmt, conn);
        }
    }

    // [화면·조건 통일 보조] 취소된 배송 이력(CANCELLED)이 실제로 존재하는지 여부
    public boolean hasCancelledShipment(long po_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "select 1 from shipments "
                    + "where po_id=? and shipment_status = 'CANCELLED'";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            rs = pstmt.executeQuery();

            return rs.next();

        } catch (SQLException e) {
            e.printStackTrace();
            return false;

        }finally {
            close(rs, pstmt, conn);
        }
    }

    // 발송 이력이 있는 발주인지 확인 (재배송 발주 포함)
    public boolean hasShippedHistory(long po_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean flag = false;
        String sql = "select 1 from shipments where po_id = ? and shipped_at is not null";
        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            rs = pstmt.executeQuery();
            flag = rs.next();
        } catch(SQLException e) {
            e.printStackTrace();
            return true;
        }finally {
            close(rs, pstmt, conn);
        }
        return flag;
        
    }//hasShippedHistory

    
    // [화면·조건 통일 보조] 미해결 업무 문제(OPEN, IN_PROGRESS) 존재 여부
    public boolean hasOpenIssue(long po_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "select 1 from order_issues "
                    + "where po_id=? and issue_status in ('OPEN', 'IN_PROGRESS')";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            rs = pstmt.executeQuery();

            return rs.next();

        }catch (SQLException e) {
            e.printStackTrace();
            return true; // 오류 시 안전하게 차단

        }finally {
            close(rs, pstmt, conn);
        }
    }

    // 4. 발주 수량 수정
    // 성공 1, 대상 없음 또는 수정 불가 0, 권한 없음 -2, 실패 -1
    public int updateOrderQuantity(long po_id, long order_quantity, String user_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        int cnt = -1;
        int permission = 0;

        long managerStorageId = 0;
        long orderStorageId = 0;

        String orderStatus = null;

        boolean oldAutoCommit = true;

        if (po_id <= 0 || order_quantity <= 0
                || user_id == null || user_id.trim().equals("")) {
            return -1;
        }

        try {
            conn = DBConnection.getInstance().getConnection();

            oldAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);

            permission = getActivePermission(conn, user_id);

            if (permission != 3) {
                conn.rollback();
                return -2;
            }

            managerStorageId = getManagerStorageId(conn, user_id);

            if (managerStorageId <= 0 || !isActiveStorage(conn, managerStorageId)) {
                conn.rollback();
                return -2;
            }

            String sql = "select storage_id, order_status "
                    + "from purchase_orders where po_id=? for update";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                orderStorageId = rs.getLong("storage_id");
                orderStatus = rs.getString("order_status");
            }

            rs.close();
            rs = null;
            pstmt.close();
            pstmt = null;

            if (orderStorageId <= 0) {
                conn.rollback();
                return 0;
            }

            if (orderStorageId != managerStorageId) {
                conn.rollback();
                return -2;
            }

            if (!"REQUESTED".equals(orderStatus)) {
                conn.rollback();
                return 0;
            }

            sql = "update purchase_orders set order_quantity=? "
                    + "where po_id=? and storage_id=? "
                    + "and order_status='REQUESTED'";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, order_quantity);
            pstmt.setLong(2, po_id);
            pstmt.setLong(3, managerStorageId);

            cnt = pstmt.executeUpdate();

            if (cnt == 1) {
                conn.commit();
            } else {
                conn.rollback();
                cnt = 0;
            }

        } catch (SQLException e) {
            e.printStackTrace();

            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

            cnt = -1;

        }finally {
            close(rs, pstmt, conn, oldAutoCommit);
        }

        return cnt;
    }

    // 5. 발주 승인 (관리자 전용, 트랜잭션 conn 공유)
    public int approveOrder(Connection conn, long po_id,
            String approve_user_id, Timestamp expected_at) throws SQLException {

        PreparedStatement pstmt = null;

        String sql = "update purchase_orders "
                + "set order_status='APPROVED', "
                + "    approve_user_id=?, "
                + "    approved_at=sysdate, "
                + "    expected_at=? "
                + "where po_id=? and order_status='REQUESTED'";

        try {
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, approve_user_id);
            pstmt.setTimestamp(2, expected_at);
            pstmt.setLong(3, po_id);

            return pstmt.executeUpdate();

        }finally {
            if (pstmt != null) pstmt.close();
        }
    }

    // 6. 발주 반려 (관리자 전용, 트랜잭션 conn 공유)
    public int rejectOrder(Connection conn, long po_id,
            String approve_user_id, String decision_reason) throws SQLException {

        PreparedStatement pstmt = null;

        String sql = "update purchase_orders "
                + "set order_status='REJECTED', "
                + "    approve_user_id=?, "
                + "    decision_reason=? "
                + "where po_id=? and order_status='REQUESTED'";

        try {
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, approve_user_id);
            pstmt.setString(2, decision_reason);
            pstmt.setLong(3, po_id);

            return pstmt.executeUpdate();

        }finally {
            if (pstmt != null) pstmt.close();
        }
    }

    // 7. 상품 준비 상태 변경 (공급업체 전용, APPROVED -> PREPARING)
    // 성공 1, 대상 없음 또는 불가 0, 권한 없음 -2, 실패 -1
    public int prepareOrder(long po_id, String user_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;

        int cnt = -1;

        boolean oldAutoCommit = true;

        if (po_id <= 0 || user_id == null || user_id.trim().equals("")) {
            return -1;
        }

        try {
            conn = DBConnection.getInstance().getConnection();

            oldAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);

            if (getActivePermission(conn, user_id) != 2) {
                conn.rollback();
                return -2;
            }

            long supply_id = getManagerSupplyId(conn, user_id);

            if (supply_id <= 0) {
                conn.rollback();
                return -2;
            }

            String sql = "update purchase_orders set order_status='PREPARING' "
                    + "where po_id=? and supply_id=? and order_status='APPROVED'";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            pstmt.setLong(2, supply_id);

            cnt = pstmt.executeUpdate();

            if (cnt == 1) {
                conn.commit();
            } else {
                conn.rollback();
                cnt = 0;
            }

        }catch (SQLException e) {
            e.printStackTrace();

            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

            cnt = -1;

        }finally {
            close(null, pstmt, conn, oldAutoCommit);
        }

        return cnt;
        
    }

    // 8. 공급 불가 거절
    // 공급업체 전용, 취소되지 않은 유효 배송이 없어야 함
    public int supplierRejectOrder(Connection conn, long po_id,
            long supply_id, String decision_reason) throws SQLException {

        if(!lockPurchaseOrder(conn, po_id)) {
            return 0;
        }

        PreparedStatement pstmt = null;

        String sql = "update purchase_orders "
                + "set order_status='REJECTED', "
                + "    decision_reason=? "
                + "where po_id=? and supply_id=? "
                + "and order_status in ('APPROVED', 'PREPARING') "
                + "and not exists ("
                + "    select 1 from shipments s "
                + "    where s.po_id = purchase_orders.po_id "
                + "    and s.shipment_status <> 'CANCELLED'"
                + ") "
                + "and not exists (select 1 from shipments h where h.po_id = purchase_orders.po_id "
                + "and h.shipped_at is not null)";

        try {
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, decision_reason);
            pstmt.setLong(2, po_id);
            pstmt.setLong(3, supply_id);

            return pstmt.executeUpdate();

        }finally {
            if (pstmt != null) pstmt.close();
        }
    }

    // 9. 발주 취소 - 발송 전
    // 관리자 전용: 취소되지 않은 유효 배송이 없어야 함
    public int cancelOrderBeforeShip(Connection conn, long po_id,
            String decision_reason) throws SQLException {

        if(!lockPurchaseOrder(conn, po_id)) {
            return 0;
        }

        PreparedStatement pstmt = null;

        String sql = "update purchase_orders "
                + "set order_status='CANCELLED', "
                + "    decision_reason=? "
                + "where po_id=? "
                + "and order_status in ('REQUESTED', 'APPROVED', 'PREPARING') "
                + "and not exists ("
                + "    select 1 from shipments s "
                + "    where s.po_id = purchase_orders.po_id "
                + "    and s.shipment_status <> 'CANCELLED'"
                + ") "
                + "and not exists (select 1 from shipments h where h.po_id = purchase_orders.po_id "
                + "and h.shipped_at is not null)";

        try {
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, decision_reason);
            pstmt.setLong(2, po_id);

            return pstmt.executeUpdate();

        }finally {
            if (pstmt != null) pstmt.close();
        }
    }

    // 10. 발주 종료 - 발송 후
    // 관리자 전용: 취소된 배송 기록이 실제 존재하고,
    // 유효 배송 및 미해결 문제가 없어야 함
    public int closeOrderAfterShip(Connection conn, long po_id,
            String decision_reason) throws SQLException {

        if(!lockPurchaseOrder(conn, po_id)) {
            return 0;
        }

        PreparedStatement pstmt = null;

        String sql = "update purchase_orders "
                + "set order_status='CANCELLED', "
                + "    decision_reason=? "
                + "where po_id=? "
                + "and order_status in ('SHIPPED', 'PREPARING') "
                + "and exists (select 1 from shipments h where h.po_id = purchase_orders.po_id "
                + "and h.shipped_at is not null) "
                + "and exists ("
                + "    select 1 from shipments s "
                + "    where s.po_id = purchase_orders.po_id "
                + "    and s.shipment_status = 'CANCELLED'"
                + ") "
                + "and not exists ("
                + "    select 1 from shipments s "
                + "    where s.po_id = purchase_orders.po_id "
                + "    and s.shipment_status <> 'CANCELLED'"
                + ") "
                + "and not exists (select 1 from shipments h join activity_logs a "
                + "on a.target_type = 'SHIPMENT' and a.target_id = to_char(h.shipment_id) "
                + "where h.po_id = purchase_orders.po_id and a.action = 'REDELIVERY' "
                + "and h.shipment_id = (select max(h2.shipment_id) from shipments h2 where h2.po_id = h.po_id) "
                + "and not exists (select 1 from activity_logs w where w.target_type = 'SHIPMENT' and w.target_id = a.target_id and w.action = 'REDELIVERY_WITHDRAW' and w.log_id > a.log_id)) "
                + "and not exists (select 1 from stock_io io where io.po_id = purchase_orders.po_id and io.io_type = 'IN') "
                + "and not exists ("
                + "    select 1 from order_issues oi "
                + "    where oi.po_id = purchase_orders.po_id "
                + "    and oi.issue_status in ('OPEN', 'IN_PROGRESS')"
                + ")";

        try {
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, decision_reason);
            pstmt.setLong(2, po_id);

            return pstmt.executeUpdate();

        }finally {
            if (pstmt != null) pstmt.close();
        }
    }

    // 최신 취소 배송에 아직 유효한 재배송 결정이 있는지 확인 (발주 종료 버튼)
    public boolean hasPendingRedelivery(long po_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean flag = true;
        String sql = "select 1 from shipments h join activity_logs a "
                   + "on a.target_type = 'SHIPMENT' and a.target_id = to_char(h.shipment_id) "
                   + "where h.po_id = ? and h.shipment_status = 'CANCELLED' and a.action = 'REDELIVERY' "
                   + "and h.shipment_id = (select max(h2.shipment_id) from shipments h2 where h2.po_id = h.po_id) "
                   + "and not exists (select 1 from activity_logs w where w.target_type = 'SHIPMENT' and w.target_id = a.target_id and w.action = 'REDELIVERY_WITHDRAW' and w.log_id > a.log_id)";
        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            rs = pstmt.executeQuery();
            flag = rs.next();
        }catch(SQLException e) {
            e.printStackTrace();
        }finally {
            close(rs, pstmt, conn);
        }
        
        return flag;
    }//hasPendingRedelivery

    // 11. 변경 전 납품 예정일 조회 및 발주 행 잠금
    public Timestamp getExpectedDate(Connection conn, long po_id)
            throws SQLException {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        Timestamp expectedAt = null;

        String sql = "select expected_at from purchase_orders "
                + "where po_id=? for update";

        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                expectedAt = rs.getTimestamp("expected_at");
            }

        }finally {

            try {
                if (rs != null) rs.close();
            } finally {
                if (pstmt != null) pstmt.close();
            }
        }

        return expectedAt;
    }

    // 12. 납품 일정 변경 (관리자 전용, 트랜잭션 conn 공유)
    public int updateExpectedDate(Connection conn, long po_id,
            Timestamp new_expected_at) throws SQLException {

        PreparedStatement pstmt = null;

        String sql = "update purchase_orders "
                + "set expected_at=? "
                + "where po_id=? "
                + "and order_status in ('APPROVED', 'PREPARING', 'SHIPPED')";

        try {
            pstmt = conn.prepareStatement(sql);

            pstmt.setTimestamp(1, new_expected_at);
            pstmt.setLong(2, po_id);

            return pstmt.executeUpdate();

        }finally {
            if (pstmt != null) pstmt.close();
        }
    }

    // 13. 발송 완료 상태 변경 (역할 4 배송 모듈 연동: PREPARING -> SHIPPED)
    // 호출 조건: conn != null, po_id > 0, 현재 order_status = 'PREPARING'
    // 반환값: 1(변경 성공), 0(상태 불일치 또는 대상 없음)
    public int shipOrder(Connection conn, long po_id) throws SQLException {

        if (conn == null || po_id <= 0) {
            return 0;
        }

        PreparedStatement pstmt = null;

        String sql = "update purchase_orders "
                + "set order_status='SHIPPED' "
                + "where po_id=? and order_status='PREPARING'";

        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);

            return pstmt.executeUpdate();

        }finally {
            if (pstmt != null) pstmt.close();
        }
    }

    // 14. 재배송 상태 복원 (역할 4 재배송 모듈 연동: SHIPPED -> PREPARING)
    // 호출 조건: conn != null, po_id > 0, 현재 order_status = 'SHIPPED'
    // 반환값: 1(복원 성공), 0(상태 불일치 또는 대상 없음)
    public int restorePreparingForRedelivery(Connection conn, long po_id)
            throws SQLException {

        if (conn == null || po_id <= 0) {
            return 0;
        }

        PreparedStatement pstmt = null;

        String sql = "update purchase_orders "
                + "set order_status='PREPARING' "
                + "where po_id=? and order_status='SHIPPED'";

        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);

            return pstmt.executeUpdate();

        }finally {
            if (pstmt != null) pstmt.close();
        }
    }

    // 15. 입고 완료 상태 변경 (역할 5 입고 모듈 연동: SHIPPED -> RECEIVED)
    // 호출 조건: conn != null, po_id > 0, 현재 order_status = 'SHIPPED'
    // 반환값: 1(입고 완료 성공), 0(상태 불일치 또는 대상 없음)
    public int receiveOrder(Connection conn, long po_id) throws SQLException {

        if (conn == null || po_id <= 0) {
            return 0;
        }

        PreparedStatement pstmt = null;

        String sql = "update purchase_orders "
                + "set order_status='RECEIVED' "
                + "where po_id=? and order_status='SHIPPED'";

        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);

            return pstmt.executeUpdate();

        }finally {
            if (pstmt != null) pstmt.close();
        }
    }

    // 활동 로그 저장
    public int insertActivityLog(Connection conn, String user_id,
            String action, String target_type, String target_id,
            String description) throws SQLException {

        PreparedStatement pstmt = null;

        String sql = "insert into activity_logs "
                + "(log_id, user_id, action, target_type, target_id, description, created_at) "
                + "values (activity_logs_seq.nextval, ?, ?, ?, ?, ?, sysdate)";

        try {
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, user_id);
            pstmt.setString(2, action);
            pstmt.setString(3, target_type);
            pstmt.setString(4, target_id);
            pstmt.setString(5, description);

            return pstmt.executeUpdate();

        }finally {
            if (pstmt != null) pstmt.close();
        }
    }

    // [보안 공통] DB 기준 현재 계정 활성(Y)·권한·소속 검증
    public boolean isValidActor(Connection conn, String user_id,
            int expectedPermission, Long expectedOrgId) throws SQLException {

        int permission = getActivePermission(conn, user_id);

        if (permission != expectedPermission) return false;

        if (expectedPermission == 1) {

            return true;

        }else if (expectedPermission == 2) {

            if (expectedOrgId == null || expectedOrgId <= 0) return false;

            return getManagerSupplyId(conn, user_id)
                    == expectedOrgId.longValue();

        }else if (expectedPermission == 3) {

            if (expectedOrgId == null || expectedOrgId <= 0) return false;

            return getManagerStorageId(conn, user_id)
                    == expectedOrgId.longValue();
        }

        return false;
        
    }

    private PurchaseOrderBean makeOrderBean(ResultSet rs) throws SQLException {

        PurchaseOrderBean ob = new PurchaseOrderBean();

        ob.setPo_id(rs.getLong("po_id"));
        ob.setSupply_id(rs.getLong("supply_id"));
        ob.setStorage_id(rs.getLong("storage_id"));
        ob.setProduct_id(rs.getLong("product_id"));
        ob.setOrder_quantity(rs.getLong("order_quantity"));

        long price = rs.getLong("order_unit_price");

        ob.setOrder_unit_price(rs.wasNull() ? null : Long.valueOf(price));

        ob.setRequest_user_id(rs.getString("request_user_id"));
        ob.setApprove_user_id(rs.getString("approve_user_id"));
        ob.setOrder_status(rs.getString("order_status"));
        ob.setRequested_at(rs.getTimestamp("requested_at"));
        ob.setApproved_at(rs.getTimestamp("approved_at"));
        ob.setExpected_at(rs.getTimestamp("expected_at"));
        ob.setDecision_reason(rs.getString("decision_reason"));

        return ob;
    }

    private int getActivePermission(Connection conn, String user_id)
            throws SQLException {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        int permission = 0;

        try {
            String sql = "select permission from users "
                    + "where user_id=? and status='Y' for update";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                permission = rs.getInt("permission");
            }

        }finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
        }

        return permission;
    }

    public long getManagerSupplyId(Connection conn, String user_id)
            throws SQLException {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        long supply_id = 0;

        try {
            String sql = "select supply_id from supply_manager where user_id=?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                supply_id = rs.getLong("supply_id");
            }

        }finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
        }

        return supply_id;
    }

    private long getManagerStorageId(Connection conn, String user_id)
            throws SQLException {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        long storage_id = 0;

        try {
            String sql = "select storage_id from storage_manager where user_id=?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                storage_id = rs.getLong("storage_id");
            }

        }finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
        }

        return storage_id;
    }

    private boolean isActiveStorage(Connection conn, long storage_id)
            throws SQLException {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        boolean result = false;

        try {
            String sql = "select storage_id from storage "
                    + "where storage_id=? and status='Y' for update";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, storage_id);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                result = true;
            }

        }finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
        }

        return result;
    }
    
    //이거 불필요할수도 아예안쓰이거나 검토해야함
    private boolean isActiveSupplier(Connection conn, long supply_id)
            throws SQLException {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        boolean result = false;

        try {
            String sql = "select supply_id from suppliers "
                    + "where supply_id=? and status='ACTIVE' for update";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, supply_id);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                result = true;
            }

        }finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
        }

        return result;
    }

    // 신규 발주 시 공급업체 계약 기간 확인 (#39 유지)
    private boolean isSupplierContractValidForNewOrder(
            Connection conn, long supply_id) throws SQLException {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        boolean result = false;

        try {
            String sql = "select supply_id from suppliers "
                    + "where supply_id=? "
                    + "and status='ACTIVE' "
                    + "and trunc(contract_start_at) <= trunc(sysdate) "
                    + "and (contract_end_at is null "
                    + "or trunc(contract_end_at) >= trunc(sysdate)) "
                    + "for update";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, supply_id);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                result = true;
            }

        }finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
        }

        return result;
    }

    private boolean isDateFormat(String date) {

        return date != null && date.matches("\\d{4}-\\d{2}-\\d{2}");
    }

    private void close(ResultSet rs, PreparedStatement pstmt, Connection conn) {

        try {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (conn != null) conn.close();

        }catch (SQLException e) {
            e.printStackTrace();
        }
    }

    private void close(ResultSet rs, PreparedStatement pstmt,
            Connection conn, boolean oldAutoCommit) {

        try {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();

            if (conn != null) {

                try {
                    conn.setAutoCommit(oldAutoCommit);

                }catch (SQLException e) {
                    e.printStackTrace();
                }

                conn.close();
            }

        }catch (SQLException e) {
            e.printStackTrace();
        }
    }
  
 // 배송 등록 가능한 소속 발주 조회
    public ArrayList<PurchaseOrderBean> selectNotShipment(String user_id) {

        ArrayList<PurchaseOrderBean> lists = new ArrayList<PurchaseOrderBean>();

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "select po.po_id "
                    + "from purchase_orders po "
                    + "where po.order_status = 'PREPARING' "
                    + "and exists ( "
                    + "    select 1 from users u "
                    + "    join supply_manager sm "
                    + "    on u.user_id = sm.user_id "
                    + "    where u.user_id = ? "
                    + "    and u.permission = 2 "
                    + "    and u.status = 'Y' "
                    + "    and sm.supply_id = po.supply_id "
                    + ") "
                    + "and not exists ( "
                    + "    select 1 from shipments s "
                    + "    where s.po_id = po.po_id "
                    + "    and s.shipment_status <> 'CANCELLED' "
                    + ") "
                    + "and (not exists (select 1 from shipments h where h.po_id = po.po_id) "
                    + "or exists (select 1 from shipments h join activity_logs a "
                    + "on a.target_type = 'SHIPMENT' and a.target_id = to_char(h.shipment_id) "
                    + "and a.action = 'REDELIVERY' where h.po_id = po.po_id "
        + "and not exists (select 1 from activity_logs w where w.target_type = 'SHIPMENT' and w.target_id = a.target_id and w.action = 'REDELIVERY_WITHDRAW' and w.log_id > a.log_id) "
                    + "and h.shipment_id = (select max(h2.shipment_id) from shipments h2 where h2.po_id = po.po_id) "
                    + "and h.shipment_status = 'CANCELLED')) "
                    + "and not exists (select 1 from stock_io io where io.po_id = po.po_id and io.io_type = 'IN') "
                    + "order by po.po_id desc";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                PurchaseOrderBean bean = new PurchaseOrderBean();

                bean.setPo_id(rs.getLong("po_id"));

                lists.add(bean);
            }

        }catch (SQLException e) {
            e.printStackTrace();
            
        }finally {
            close(rs, pstmt, conn);
        }

        return lists;
    }
    
    //발주 행 잠금 (트랜잭션 공통 사용)
    public boolean lockPurchaseOrder(Connection conn, long po_id)
            throws SQLException {

        String sql = "select po_id from purchase_orders "
                   + "where po_id = ? for update";

        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setLong(1, po_id);

            try (ResultSet rs = pstmt.executeQuery()) {
                return rs.next();
            }
        }
    }

	/*
	 * // 배송 등록 시 발주 상태 변경 (트랜잭션 conn 공유) public int updateShipment(Connection conn,
	 * long po_id) throws SQLException { String sql =
	 * "update purchase_orders set order_status = 'PREPARING' where po_id = ?"; try
	 * (PreparedStatement pstmt = conn.prepareStatement(sql)) { pstmt.setLong(1,
	 * po_id); return pstmt.executeUpdate(); } }
	 */

    // 배송 취소 연동: 발주도 CANCELLED (PREPARING / SHIPPED -> CANCELLED)
    public int cancelOrderByShipment(Connection conn, long po_id) throws SQLException {
        String sql = "update purchase_orders "
                + "set order_status = 'CANCELLED', "
                + "    decision_reason = '배송 취소' "
                + "where po_id = ? "
                + "and order_status in ('PREPARING', 'SHIPPED')";

        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setLong(1, po_id);
            return pstmt.executeUpdate();
        }
    }
}