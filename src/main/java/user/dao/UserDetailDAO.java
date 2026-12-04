package user.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import common.DBConnection;
import user.bean.UserDetailBean;

public class UserDetailDAO {

    private static UserDetailDAO dao;

    private UserDetailDAO() {
    }

    public static UserDetailDAO getInstance() {
        if (dao == null) {
            dao = new UserDetailDAO();
        }
        return dao;
    }

    // 사용자 상세정보 조회
    public UserDetailBean getUserDetail(String user_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        UserDetailBean udb = null;

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "select user_id, name, email, phone "
                       + "from users_detail where user_id=?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);

            rs = pstmt.executeQuery();

            if(rs.next()) {

                udb = new UserDetailBean();

                udb.setUser_id(rs.getString("user_id"));
                udb.setName(rs.getString("name"));
                udb.setEmail(rs.getString("email"));
                udb.setPhone(rs.getString("phone"));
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

        return udb;
    }

    // 사용자 상세정보 수정
    public int updateUserDetail(UserDetailBean udb) {

        Connection conn = null;
        PreparedStatement pstmt = null;

        int cnt = -1;

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "update users_detail "
                       + "set name=?, email=?, phone=? "
                       + "where user_id=?";

            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, udb.getName());
            pstmt.setString(2, udb.getEmail());
            pstmt.setString(3, udb.getPhone());
            pstmt.setString(4, udb.getUser_id());

            cnt = pstmt.executeUpdate();

        } catch(SQLException e) {
            e.printStackTrace();

            cnt = -1;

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
