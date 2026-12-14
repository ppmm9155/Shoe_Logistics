package user.dao;

import java.sql.*;
import java.util.ArrayList;

import common.AuthCheck;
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
        bean.setPermission(rs.getInt("permission"));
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

    // 관리자용 실제 활동 유형 목록 조회
    public ArrayList<String> getActionTypes(String user_id){
        if(!AuthCheck.hasPermission(user_id, 1)){
            return null;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        ArrayList<String> lists = new ArrayList<String>();

        String sql = "select distinct action from activity_logs order by action";

        try{
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            while(rs.next()){
                lists.add(rs.getString("action"));
            }
        }catch(SQLException e){
            e.printStackTrace();
            return null;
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
    } //getActionTypes

    // 기존 활동 로그 검색
    public ArrayList<ActivityLogBean> searchActivityLog(String permission, String keyword) {
        return searchActivityLog(permission, keyword, "ALL");
    } //searchActivityLog

    // 권한, 사용자 아이디 및 활동 유형별 검색
    public ArrayList<ActivityLogBean> searchActivityLog(String permission, String keyword, String action) {
    	Connection conn=null;
    	PreparedStatement pstmt=null;
    	ResultSet rs=null;
    	
    	ArrayList<ActivityLogBean> lists=new ArrayList<ActivityLogBean>();
    	String sql="select a.*, u.permission from activity_logs a join users u on a.user_id = u.user_id\r\n"
    	           + " where (? = '0' or u.permission = ?) and upper(a.user_id) like upper(?)\r\n"
    	           + " and (? = 'ALL' or a.action = ?) "
    	           + " order by a.created_at desc, a.log_id desc";
    	try {
    		conn = DBConnection.getInstance().getConnection();
    		pstmt = conn.prepareStatement(sql);

    		pstmt.setString(1, permission);
    		pstmt.setString(2, permission);
    		pstmt.setString(3, "%" + (keyword == null ? "" : keyword.trim()) + "%");
            pstmt.setString(4, action);
            pstmt.setString(5, action);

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
    
    
    // 권한, 사용자 아이디 및 활동 유형별 검색
    public int getActivityLogCount(String permission, String keyword, String action) {
    	Connection conn=null;
    	PreparedStatement pstmt=null;
    	ResultSet rs=null;
    	
    	int count = -1;
    	String sql="select count(*) as cnt from activity_logs a join users u on a.user_id = u.user_id\r\n"
    	           + " where (? = '0' or u.permission = ?) and upper(a.user_id) like upper(?)\r\n"
    	           + " and (? = 'ALL' or a.action = ?) ";
    	try {
    		conn = DBConnection.getInstance().getConnection();
    		pstmt = conn.prepareStatement(sql);

    		pstmt.setString(1, permission);
    		pstmt.setString(2, permission);
    		pstmt.setString(3, "%" + (keyword == null ? "" : keyword.trim()) + "%");
            pstmt.setString(4, action);
            pstmt.setString(5, action);

    		rs = pstmt.executeQuery();
			if(rs.next()) {
                count = rs.getInt("cnt");
            }
		} catch (SQLException e) {
			e.printStackTrace();
			return -1; // 조회 실패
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
    	return count; // 정상 조회
    }
    
    
    // 권한, 사용자 아이디 및 활동 유형별 검색
    public ArrayList<ActivityLogBean> searchActivityLog(String permission, String keyword, String action, int startRow, int endRow) {
    	Connection conn=null;
    	PreparedStatement pstmt=null;
    	ResultSet rs=null;
    	
    	ArrayList<ActivityLogBean> lists=new ArrayList<ActivityLogBean>();
    	String sql="select * from (select rownum as rank, t.* from (select a.*, u.permission from activity_logs a join users u on a.user_id = u.user_id\r\n"
    	           + " where (? = '0' or u.permission = ?) and upper(a.user_id) like upper(?)\r\n"
    	           + " and (? = 'ALL' or a.action = ?) "
    	           + " order by a.created_at desc, a.log_id desc) t) where rank between ? and ? order by rank";
    	try {
    		conn = DBConnection.getInstance().getConnection();
    		pstmt = conn.prepareStatement(sql);

    		pstmt.setString(1, permission);
    		pstmt.setString(2, permission);
    		pstmt.setString(3, "%" + (keyword == null ? "" : keyword.trim()) + "%");
            pstmt.setString(4, action);
            pstmt.setString(5, action);
            pstmt.setInt(6, startRow);
            pstmt.setInt(7, endRow);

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
    
    
    // 최근 활동 기록 5건 조회 (관리자 전용)
    public ArrayList<ActivityLogBean> getRecentActivityLogs(String user_id) {
        if(!AuthCheck.hasPermission(user_id, 1)){
            return null;
        }
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        ArrayList<ActivityLogBean> lists = new ArrayList<>();
        String sql = "select a.*, u.permission from activity_logs a join users u on a.user_id = u.user_id order by a.created_at desc, a.log_id desc fetch first 5 rows only";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            while(rs.next()){
                lists.add(makeActivityLogBean(rs));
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

    
    
    
    
    
    
    
    
    
}