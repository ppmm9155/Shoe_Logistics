package user.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import common.DBConnection;
import user.bean.StorageManagerBean;

public class StorageManagerDAO {

    private static StorageManagerDAO dao;

    private StorageManagerDAO() {
    }

    public static StorageManagerDAO getInstance() {
        if (dao == null) {
            dao = new StorageManagerDAO();
        }
        return dao;
    }

    // 담당 창고 조회
    public StorageManagerBean getStorageManager(String user_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        StorageManagerBean stmb = null;

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "select user_id, storage_id "
                       + "from storage_manager where user_id=?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);

            rs = pstmt.executeQuery();

            if(rs.next()) {

                stmb = new StorageManagerBean();

                stmb.setUser_id(rs.getString("user_id"));
                stmb.setStorage_id(rs.getLong("storage_id"));
            }

        } catch(SQLException e) {
            e.printStackTrace();

        } finally {
            try {
                if(rs != null) rs.close();
            } catch(SQLException e) {
                e.printStackTrace();
            }

            try {
                if(pstmt != null) pstmt.close();
            } catch(SQLException e) {
                e.printStackTrace();
            }

            try {
                if(conn != null) conn.close();
            } catch(SQLException e) {
                e.printStackTrace();
            }
        }
        return stmb;
    }
    
    public String getStorageManagerByStorage_id(String storage_id) {
    	String managers = "";
    	
    	Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
    	
    	String sql = "select * from storage_manager where storage_id = ?";
    	
    	try {
    		
    		conn = DBConnection.getInstance().getConnection();
    		
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setString(1, storage_id);
			
			rs = pstmt.executeQuery();
			
			while(rs.next()) {
				managers += rs.getString("user_id") + " ";
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
                if(rs != null) rs.close();
            } catch(SQLException e) {
                e.printStackTrace();
            }

            try {
                if(pstmt != null) pstmt.close();
            } catch(SQLException e) {
                e.printStackTrace();
            }

            try {
                if(conn != null) conn.close();
            } catch(SQLException e) {
                e.printStackTrace();
            }
		}
    	
    	return managers;
    }
    
    
    
    //창고 소속 수정
    public int updateStorageManager(StorageManagerBean stmb){
    	Connection conn = null;
        PreparedStatement pstmt = null;
    	int cnt=-1;
    	String sql="update storage_manager set storage_id=? where user_id=?";
    	try {
    		conn = DBConnection.getInstance().getConnection();
			pstmt=conn.prepareStatement(sql);
			pstmt.setLong(1, stmb.getStorage_id());
			pstmt.setString(2, stmb.getUser_id());
			cnt=pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
            try {
                if(pstmt != null) pstmt.close();
            } catch(SQLException e) {
                e.printStackTrace();
            }

            try {
                if(conn != null) conn.close();
            } catch(SQLException e) {
                e.printStackTrace();
            }
        }
    	
    	return cnt;
    }
    
    
}
