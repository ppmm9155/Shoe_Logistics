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

    // 알림 생성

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