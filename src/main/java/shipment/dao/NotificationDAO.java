package shipment.dao;

import java.sql.*;
import java.util.ArrayList;
import common.DBConnection;
import shipment.bean.NotificationBean;


public class NotificationDAO {

    private static final NotificationDAO instance = new NotificationDAO();

    private NotificationDAO() {
    }

    public static NotificationDAO getInstance() {
        return instance;
    }

    // 알림 대상 사용자 조회
    public ArrayList<String> getNotificationUsers(
            Connection conn, long issue_id) throws SQLException {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<String> lists = new ArrayList<String>();

        String sql = "select u.user_id "
                   + "from users u "
                   + "join order_issues oi on oi.issue_id = ? "
                   + "join purchase_orders po on oi.po_id = po.po_id "
                   + "where u.status = 'Y' "
                   + "and (u.permission = 1 "
                   + "or (u.permission = 2 and exists ("
                   + "select 1 from supply_manager sm "
                   + "where sm.user_id = u.user_id "
                   + "and sm.supply_id = po.supply_id)) "
                   + "or (u.permission = 3 and exists ("
                   + "select 1 from storage_manager stm "
                   + "where stm.user_id = u.user_id "
                   + "and stm.storage_id = po.storage_id))) "
                   + "and not exists ("
                   + "select 1 from notifications n "
                   + "where n.user_id = u.user_id "
                   + "and n.issue_id = oi.issue_id)";

        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, issue_id);

            rs = pstmt.executeQuery();

            while(rs.next()) {
                lists.add(rs.getString("user_id"));
            }

        } finally {
            if(rs != null) {
                rs.close();
            }
            if(pstmt != null) {
                pstmt.close();
            }
        }

        return lists;

    }//getNotificationUsers


    // 알림 생성 (사용자 한 명)
    public int insertNotification(Connection conn,
            String user_id, long issue_id, String message)
            throws SQLException {

        PreparedStatement pstmt = null;

        int cnt = -1;

        String sql = "insert into notifications ("
                   + "notification_id, user_id, issue_id, "
                   + "message, is_read, created_at) "
                   + "values (notifications_seq.nextval, "
                   + "?, ?, ?, 'N', sysdate)";

        try {
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, user_id);
            pstmt.setLong(2, issue_id);
            pstmt.setString(3, message);

            cnt = pstmt.executeUpdate();

        } finally {
            if(pstmt != null) {
                pstmt.close();
            }
        }

        return cnt;

    }//insertNotification


    // 업무 문제 관련 전체 사용자 알림 등록
    public int insertIssueNotifications(Connection conn,
            long issue_id, String message) throws SQLException {

        int cnt = 0;

        // 알림 대상 사용자 조회
        ArrayList<String> lists = getNotificationUsers(conn, issue_id);

        // 조회된 사용자에게 알림 등록
        for(String user_id : lists) {

            int result = insertNotification(conn, user_id, issue_id, message);

            // 알림 등록 실패 시 강제로 예외 발생
            if(result != 1) {
                throw new SQLException("알림 등록 실패");
            }

            cnt += result;
        }

        // 전체 알림 등록 건수 반환
        return cnt;

    }//insertIssueNotifications

    // 본인 알림 목록 조회
    public ArrayList<NotificationBean> getNotificationList(String user_id){
    	Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        ArrayList<NotificationBean> lists=new ArrayList<NotificationBean>();
        
        String sql="select * from notifications where user_id=?\r\n"
        			+" order by created_at desc, notification_id desc";
        
        try {
            conn = DBConnection.getInstance().getConnection();
			pstmt=conn.prepareStatement(sql);
			pstmt.setString(1, user_id);
			rs=pstmt.executeQuery();
			while(rs.next()) {
				NotificationBean nb=new NotificationBean();
				nb.setNotification_id(rs.getLong("notification_id"));
                nb.setUser_id(rs.getString("user_id"));
                nb.setIssue_id(rs.getLong("issue_id"));
                nb.setMessage(rs.getString("message"));
                nb.setIs_read(rs.getString("is_read"));
                nb.setCreated_at(rs.getTimestamp("created_at"));
                nb.setRead_at(rs.getTimestamp("read_at"));
                lists.add(nb);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}finally{
            try{
                if(rs != null) rs.close();
            }catch(SQLException e){
                e.printStackTrace();
            }
            try{
                if(pstmt != null) pstmt.close();
            }catch(SQLException e){
                e.printStackTrace();
            }
            try{
                if(conn != null) conn.close();
            }catch(SQLException e){
                e.printStackTrace();
            }
        }
        return lists;
    }
    
    
    // 읽지 않은 알림 개수 조회

    // 알림 읽음 처리
    public int readNotification(long notification_id, String user_id){
        Connection conn = null;
        PreparedStatement pstmt = null;
        int cnt=-1;
        
        if(notification_id <= 0 || user_id == null || user_id.isBlank()){
            return 0;
        }
        
        String sql="update notifications set is_read='Y', read_at=sysdate\r\n"
                + " where notification_id=? and user_id=? and is_read='N'";
        
        try {
            conn = DBConnection.getInstance().getConnection();
			pstmt=conn.prepareStatement(sql);
			pstmt.setLong(1, notification_id);
			pstmt.setString(2, user_id);
			cnt=pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
			try{
                if(pstmt != null) pstmt.close();
            }catch(SQLException e){
                e.printStackTrace();
            }
            try{
                if(conn != null) conn.close();
            }catch(SQLException e){
                e.printStackTrace();
            }
		}
        return cnt;
    }
    
    
    // 중복 알림 검사

    
    // DB 자원 종료
    private void close(AutoCloseable obj){
    	 try{
             if(obj != null) obj.close();
         }catch(Exception e){
             e.printStackTrace();
         }
    }
    
    
    
}