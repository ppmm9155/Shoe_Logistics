package user.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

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
}
