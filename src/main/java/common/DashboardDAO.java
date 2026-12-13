package common;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;

import purchase.bean.PurchaseOrderBean;

public class DashboardDAO {
	private static final DashboardDAO instance = new DashboardDAO();

    private DashboardDAO() {
    }

    public static DashboardDAO getInstance() {
        return instance;
    }

    // 공통 건수 조회 메서드
    private int getCount(String sql, String user_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;
        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            if(user_id != null){
                pstmt.setString(1, user_id);
            }
            rs = pstmt.executeQuery();
            if(rs.next()){
                count = rs.getInt(1);
            }
        } catch(SQLException e){
            e.printStackTrace();
            return -1;
        } finally {
            try {
                if(rs != null) rs.close();
            } catch(SQLException e){
                e.printStackTrace();
            }
            try {
                if(pstmt != null) pstmt.close();
            } catch(SQLException e){
                e.printStackTrace();
            }
            try {
                if(conn != null) conn.close();
            } catch(SQLException e){
                e.printStackTrace();
            }
        }
        return count;
    }

    
    // 발주 관련 권한별 조회 조건
    private String getOrderCondition(int permission) {
        if(permission == 1){
            return " and 1 = 1";
        }else if(permission == 3){
            return " and p.storage_id in (select storage_id from storage_manager where user_id = ?)";
        }else if(permission == 2){
            return " and p.supply_id in (select supply_id from supply_manager where user_id = ?)";
        }
        return " and 1 = 0";
    }


    // 권한 및 소속 조회를 위한 공통 메서드
    private int getOrderRelatedCount(String sql, int permission, String user_id) {
        if(user_id == null || user_id.isBlank()){
            return -1;
        }

        // DB에 저장된 실제 권한 확인
        if(permission < 1 || permission > 3 || !AuthCheck.hasPermission(user_id, permission)){
            return -1;
        }
        sql += getOrderCondition(permission);
        if(permission == 1){
            return getCount(sql, null);
        }
        return getCount(sql, user_id);
    }



    // 1. 발주 요청 건수
    public int getOrderCount(int permission, String user_id) {

        String sql = "select count(*) from purchase_orders p where p.order_status = 'REQUESTED'";

        return getOrderRelatedCount(sql, permission, user_id);
    }



    // 2. 승인 및 준비 중인 발주 건수
    public int getApproveCount(int permission, String user_id) {
        String sql = "select count(*) from purchase_orders p where p.order_status in ('APPROVED', 'PREPARING')";
        return getOrderRelatedCount(sql, permission, user_id);
    }

    // 3. 배송 중인 건수
    public int getShipmentCount(int permission, String user_id) {
        String sql = "select count(*) from shipments s join purchase_orders p on s.po_id = p.po_id\r\n"
                   + " where s.shipment_status = 'SHIPPING'";
        return getOrderRelatedCount(sql, permission, user_id);
    }

    // 4. 입고 완료 건수: 공급업체는 발주, 관리자와 창고 관리자는 입고 이력
    public int getStockInCount(int permission, String user_id) {
        if(permission == 2){
            String sql = "select count(*) from purchase_orders p where p.order_status = 'RECEIVED'";
            return getOrderRelatedCount(sql, permission, user_id);
        }
        return getStockIOCount(permission, user_id, "IN");
    }
    
    // 5. 출고 건수
    public int getStockOutCount(int permission, String user_id) {
        return getStockIOCount(permission, user_id, "OUT");
    }

    // 물류 이력과 같은 범위에서 입고 또는 출고 이력 건수 조회
    private int getStockIOCount(int permission, String user_id, String io_type) {
        if(user_id == null || user_id.isBlank()){
            return -1;
        }

        if((permission != 1 && permission != 3) || !AuthCheck.hasPermission(user_id, permission)){
            return -1;
        }
        String sql = "select count(*) from stock_io where io_type = '" + io_type + "'";

        // 관리자는 전체 창고, 창고 관리자는 소속 창고 조회
        if(permission == 1){
            return getCount(sql, null);
        }
        sql += " and storage_id in (select storage_id from storage_manager where user_id = ?)";
        return getCount(sql, user_id);
    }

    
    // 6. 발주 승인 대기 건수
    public int getPendingOrderCount(int permission, String user_id) {
        return getOrderCount(permission, user_id);
    }
    
    
    // 7. 미답변 문의사항 건수 (관리자 전용)
    public int getUnansweredInquiryCount(String user_id) {
        if(user_id == null || user_id.isBlank() || !AuthCheck.hasPermission(user_id, 1)){
            return -1;
        }

        String sql = "select count(*) from inquiries where status = 'PENDING'";
        return getCount(sql, null);
    }

    
    // 8. 미해결 업무 문제 건수
    public int getUnresolvedIssueCount(int permission, String user_id) {
        String sql = "select count(*) from order_issues i join purchase_orders p on i.po_id = p.po_id\r\n"
                   + " where i.issue_status in ('OPEN', 'IN_PROGRESS')";
        return getOrderRelatedCount(sql, permission, user_id);
    }
    
    
    // 9. 배송 처리 대기 건수
    public int getPendingShipmentCount(int permission, String user_id) {
        return getApproveCount(permission, user_id);
    }
    
    
    // 10. 입고 확인 대기 건수
    public int getPendingReceiptCount(int permission, String user_id) {
        String sql = "select count(*) from purchase_orders p "
                   + "join shipments s on s.po_id = p.po_id "
                   + "where p.order_status = 'SHIPPED' and s.shipment_status = 'DELIVERED' "
                   + "and s.cancelled_at is null "
                   + "and not exists (select 1 from stock_io io "
                   + "where io.po_id = p.po_id and io.io_type = 'IN')";
        return getOrderRelatedCount(sql, permission, user_id);
    }


    // 11. 읽지 않은 알림 건수
    public int getUnreadNotificationCount(String user_id) {
        if(user_id == null || user_id.isBlank()){
            return -1;
        }

        String sql = "select count(*) from notifications where user_id = ? and is_read = 'N'";
        return getCount(sql, user_id);
    }
    
    // 12. 최근 발주 내역 5건 조회
    public ArrayList<PurchaseOrderBean> getRecentOrders(int permission, String user_id) {
    	Connection conn = null;
    	PreparedStatement pstmt = null;
    	ResultSet rs = null;
    	
        if(user_id == null || user_id.isBlank()){
            return null;
        }

        // 공급업체 및 창고 관리자만 조회
        if((permission != 2 && permission != 3)
            || !AuthCheck.hasPermission(user_id, permission)){
            return null;
        }

        ArrayList<PurchaseOrderBean> lists = new ArrayList<>();

        String sql = "select p.po_id, p.order_status, p.requested_at from purchase_orders p where 1 = 1";

        // 소속별 조회 조건
        sql += getOrderCondition(permission);

        // 최신 발주 5건
        sql += " order by p.requested_at desc, p.po_id desc fetch first 5 rows only";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);
            rs = pstmt.executeQuery();
            while(rs.next()){
                PurchaseOrderBean bean = new PurchaseOrderBean();
                bean.setPo_id(rs.getLong("po_id"));
                bean.setOrder_status(rs.getString("order_status"));
                bean.setRequested_at(rs.getTimestamp("requested_at"));

                lists.add(bean);
            }
        } catch(SQLException e){
            e.printStackTrace();
            return null;
        } finally {
            try {
                if(rs != null) rs.close();
            } catch(SQLException e){
                e.printStackTrace();
            }
            try {
                if(pstmt != null) pstmt.close();
            } catch(SQLException e){
                e.printStackTrace();
            }
            try {
                if(conn != null) conn.close();
            } catch(SQLException e){
                e.printStackTrace();
            }
        }
        return lists;
    }
    
    
 // 13. 공급업체 발주 및 배송 통계
    public Map<String, Long> getSupplierStats(String user_id) {

        if(user_id == null || user_id.isBlank() || !AuthCheck.hasPermission(user_id, 2)){
            return null;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        Map<String, Long> stats = new HashMap<>();

        String sql = "select "
            + "nvl(sum(p.order_quantity), 0) as total_qty, "
            + "nvl(sum(case when p.order_status in ('APPROVED', 'PREPARING') "
            + "then p.order_quantity else 0 end), 0) as preparing_qty, "
            + "nvl(sum(case when p.order_status = 'SHIPPED' "
            + "then p.order_quantity else 0 end), 0) as shipped_qty, "
            + "nvl(sum(case when p.order_status = 'RECEIVED' "
            + "then p.order_quantity else 0 end), 0) as received_qty "
            + "from purchase_orders p "
            + "where p.requested_at >= trunc(sysdate) - 29 "
            + "and p.requested_at < trunc(sysdate) + 1 ";

        sql += getOrderCondition(2);

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);
            rs = pstmt.executeQuery();
            if(rs.next()){
                stats.put("total_qty", rs.getLong("total_qty"));
                stats.put("preparing_qty", rs.getLong("preparing_qty"));
                stats.put("shipped_qty", rs.getLong("shipped_qty"));
                stats.put("received_qty", rs.getLong("received_qty"));
            }

        } catch(SQLException e){
            e.printStackTrace();
            return null;
        } finally {
            try {
                if(rs != null) rs.close();
            } catch(SQLException e){
                e.printStackTrace();
            }
            try {
                if(pstmt != null) pstmt.close();
            } catch(SQLException e){
                e.printStackTrace();
            }
            try {
                if(conn != null) conn.close();
            } catch(SQLException e){
                e.printStackTrace();
            }
        }
        return stats;
    }
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    

}

