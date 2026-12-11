package user.dao;

import java.sql.*;
import java.util.ArrayList;

import common.DBConnection;
import user.bean.ActivityLogBean;

public class ActivityLogDAO {

    private static final ActivityLogDAO instance = new ActivityLogDAO();

    private ActivityLogDAO() {
    }

    public static ActivityLogDAO getInstance() {
        return instance;
    }

    private ActivityLogBean makeActivityLogBean(ResultSet rs) throws SQLException {
    	ActivityLogBean bean=new ActivityLogBean();
    	bean.setLog_id(rs.getLong("log_id"));
        bean.setUser_id(rs.getString("user_id"));
        bean.setAction(rs.getString("action"));
        bean.setTarget_type(rs.getString("target_type"));
        bean.setTarget_id(rs.getString("target_id"));
        bean.setDescription(rs.getString("description"));
        bean.setCreated_at(rs.getTimestamp("created_at"));
    	return bean;
    }
    // 활동 로그 등록
    public int insertActivityLog(Connection conn,
            String user_id,
            String action,
            String target_type,
            String target_id,
            String description) throws SQLException {

        PreparedStatement pstmt = null;

        String sql = "insert into activity_logs "
                   + "(log_id, user_id, action, target_type, "
                   + "target_id, description, created_at) "
                   + "values (activity_logs_seq.nextval, ?, ?, ?, ?, ?, sysdate)";
        try {
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, user_id);
            pstmt.setString(2, action);
            pstmt.setString(3, target_type);
            pstmt.setString(4, target_id);
            pstmt.setString(5, description);

            return pstmt.executeUpdate();
        } finally {
            if (pstmt != null) {
                pstmt.close();
            }
        }
    }

    // 권한별 활동 로그 조회 및 사용자 아이디 검색
    public ArrayList<ActivityLogBean> searchActivityLog(String permission, String keyword) {
    	Connection conn=null;
    	PreparedStatement pstmt=null;
    	ResultSet rs=null;
    	
    	ArrayList<ActivityLogBean> lists=new ArrayList<ActivityLogBean>();
    	String sql="select a.* from activity_logs a join users u on a.user_id = u.user_id\r\n"
    	           + " where (? = '0' or u.permission = ?) and upper(a.user_id) like upper(?)\r\n"
    	           + " order by a.created_at desc, a.log_id desc";
    	try {
    		conn = DBConnection.getInstance().getConnection();
    		pstmt = conn.prepareStatement(sql);

    		pstmt.setString(1, permission);
    		pstmt.setString(2, permission);
    		pstmt.setString(3, "%" + (keyword == null ? "" : keyword.trim()) + "%");

    		rs = pstmt.executeQuery();
			while(rs.next()) {
				lists.add(makeActivityLogBean(rs));
			}
		} catch (SQLException e) {
			e.printStackTrace();
			return null; // 조회 실패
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
    	return lists; // 정상 조회
    }
    
    
    // 활동 로그 전체 조회

    // 사용자별 활동 로그 조회

    // 기간별 활동 로그 검색

}