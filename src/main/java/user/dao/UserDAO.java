package user.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import common.DBConnection;
import user.bean.UserBean;

public class UserDAO {

    private static UserDAO dao;

    public static UserDAO getInstance() {
        if (dao == null) {
            dao = new UserDAO();
        }
        return dao;
    } // getInstance

    public UserBean makeUserBean(ResultSet rs) throws SQLException {
        UserBean ub = new UserBean();

        ub.setUser_id(rs.getString("user_id"));
        ub.setPermission(rs.getInt("permission"));
        ub.setStatus(rs.getString("status"));
        ub.setCreated_at(rs.getTimestamp("created_at"));
        ub.setLast_login_at(rs.getTimestamp("last_login_at"));

        return ub;
    } // makeUserBean

    public UserBean UserLogin(String user_id, String user_pw) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        UserBean ub = null;
        String sql = "select * from users where user_id=? and user_pw=? and status='Y'";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);
            pstmt.setString(2, user_pw);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                ub = makeUserBean(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null)
                    rs.close();
                if (pstmt != null)
                    pstmt.close();
                if (conn != null)
                    conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return ub;
    } // 로그인 검사

    public UserBean getUser(String user_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        UserBean ub = null;
        String sql = "select user_id, permission, status, created_at, last_login_at "
                   + "from users where user_id=?";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                ub = makeUserBean(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null)
                    rs.close();
                if (pstmt != null)
                    pstmt.close();
                if (conn != null)
                    conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return ub;
    } // 사용자 한 명 조회

    public ArrayList<UserBean> getAllUser() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<UserBean> lists = new ArrayList<UserBean>();
        String sql = "select * from users order by created_at desc";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                UserBean ub = makeUserBean(rs);
                lists.add(ub);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null)
                    rs.close();
                if (pstmt != null)
                    pstmt.close();
                if (conn != null)
                    conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return lists;
    } // 사용자 목록 조회
    
    
}