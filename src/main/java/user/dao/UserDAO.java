package user.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import common.DBConnection;
import user.bean.UserBean;
import user.bean.UserDetailBean;

public class UserDAO {
    // 로그인 검사


    // 사용자 목록 조회


    // 사용자 상세 조회
    public UserBean selectUser(String user_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        UserBean bean = null;

        String sql = "SELECT * FROM users WHERE user_id = ?";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                bean = new UserBean();
                bean.setUser_id(rs.getString("user_id"));
                bean.setUser_pw(rs.getString("user_pw"));
                bean.setPermission(rs.getInt("permission"));
                bean.setStatus(rs.getString("status"));
                bean.setCreated_at(rs.getTimestamp("created_at"));
                bean.setLast_login_at(rs.getTimestamp("last_login_at"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (SQLException e) { e.printStackTrace(); }
            try { if (pstmt != null) pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
            try { if (conn != null) conn.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
        return bean;
    }

    public boolean isDuplicateId(String user_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean isDup = false;

        String sql = "SELECT COUNT(*) FROM users WHERE user_id = ?";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);
            rs = pstmt.executeQuery();

            if (rs.next() && rs.getInt(1) > 0) {
                isDup = true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (SQLException e) { e.printStackTrace(); }
            try { if (pstmt != null) pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
            try { if (conn != null) conn.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
        return isDup;
    }

    // 사용자 등록
    public boolean insertUser(UserBean user, UserDetailBean detail, long orgId, String adminId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        boolean result = false;

        String sqlUser = "INSERT INTO users (user_id, user_pw, permission, status, created_at) VALUES (?, ?, ?, 'Y', SYSDATE)";
        String sqlDetail = "INSERT INTO users_detail (user_id, name, email, phone) VALUES (?, ?, ?, ?)";
        String sqlSupply = "INSERT INTO supply_manager (user_id, supply_id) VALUES (?, ?)";
        String sqlStorage = "INSERT INTO storage_manager (user_id, storage_id) VALUES (?, ?)";
        String sqlLog = "INSERT INTO activity_logs (log_id, user_id, action, target_type, target_id, description, created_at) "
                      + "VALUES (activity_logs_seq.NEXTVAL, ?, 'USER_CREATE', 'USER', ?, ?, SYSDATE)";

        try {
            conn = DBConnection.getInstance().getConnection();
            conn.setAutoCommit(false);

            // 1. users INSERT
            pstmt = conn.prepareStatement(sqlUser);
            pstmt.setString(1, user.getUser_id());
            pstmt.setString(2, user.getUser_pw());
            pstmt.setInt(3, user.getPermission());
            pstmt.executeUpdate();
            pstmt.close();

            // 2. users_detail INSERT
            pstmt = conn.prepareStatement(sqlDetail);
            pstmt.setString(1, detail.getUser_id());
            pstmt.setString(2, detail.getName());
            pstmt.setString(3, detail.getEmail());
            pstmt.setString(4, detail.getPhone());
            pstmt.executeUpdate();
            pstmt.close();

            // 3. 권한 2(공급업체) 또는 3(창고 관리자)인 경우 소속 등록
            if (user.getPermission() == 2) {
                pstmt = conn.prepareStatement(sqlSupply);
                pstmt.setString(1, user.getUser_id());
                pstmt.setLong(2, orgId);
                pstmt.executeUpdate();
                pstmt.close();
            } else if (user.getPermission() == 3) {
                pstmt = conn.prepareStatement(sqlStorage);
                pstmt.setString(1, user.getUser_id());
                pstmt.setLong(2, orgId);
                pstmt.executeUpdate();
                pstmt.close();
            }

            // 4. 활동 로그 기록
            pstmt = conn.prepareStatement(sqlLog);
            pstmt.setString(1, adminId);
            pstmt.setString(2, user.getUser_id());
            pstmt.setString(3, "신규 사용자 등록 (권한: " + user.getPermission() + ")");
            pstmt.executeUpdate();

            conn.commit();
            result = true;

        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
        } finally {
            try { if (conn != null) conn.setAutoCommit(true); } catch (SQLException e) { e.printStackTrace(); }
            try { if (pstmt != null) pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
            try { if (conn != null) conn.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
        return result;
    }

    // 사용자 정보 수정
    public boolean updateUser(UserBean user, UserDetailBean detail, String adminId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        boolean result = false;

        boolean changePw = (user.getUser_pw() != null && !user.getUser_pw().trim().isEmpty());
        String sqlUserPw = "UPDATE users SET user_pw = ? WHERE user_id = ?";
        String sqlDetail = "UPDATE users_detail SET name = ?, email = ?, phone = ? WHERE user_id = ?";
        String sqlLog = "INSERT INTO activity_logs (log_id, user_id, action, target_type, target_id, description, created_at) "
                      + "VALUES (activity_logs_seq.NEXTVAL, ?, 'USER_UPDATE', 'USER', ?, ?, SYSDATE)";

        try {
            conn = DBConnection.getInstance().getConnection();
            conn.setAutoCommit(false);

            // 1. 새 비밀번호 입력 시에만 수정
            if (changePw) {
                pstmt = conn.prepareStatement(sqlUserPw);
                pstmt.setString(1, user.getUser_pw());
                pstmt.setString(2, user.getUser_id());
                pstmt.executeUpdate();
                pstmt.close();
            }

            // 2. users_detail 수정
            pstmt = conn.prepareStatement(sqlDetail);
            pstmt.setString(1, detail.getName());
            pstmt.setString(2, detail.getEmail());
            pstmt.setString(3, detail.getPhone());
            pstmt.setString(4, detail.getUser_id());
            pstmt.executeUpdate();
            pstmt.close();

            // 3. 활동 로그 기록
            pstmt = conn.prepareStatement(sqlLog);
            pstmt.setString(1, adminId);
            pstmt.setString(2, user.getUser_id());
            pstmt.setString(3, "사용자 상세정보 수정" + (changePw ? " (비밀번호 변경 포함)" : ""));
            pstmt.executeUpdate();

            conn.commit();
            result = true;

        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
        } finally {
            try { if (conn != null) conn.setAutoCommit(true); } catch (SQLException e) { e.printStackTrace(); }
            try { if (pstmt != null) pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
            try { if (conn != null) conn.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
        return result;
    }

    // 사용자 비활성화
    public boolean updateUserStatus(String targetUserId, String status, String adminId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        boolean result = false;

        String sqlStatus = "UPDATE users SET status = ? WHERE user_id = ?";
        String sqlLog = "INSERT INTO activity_logs (log_id, user_id, action, target_type, target_id, description, created_at) "
                      + "VALUES (activity_logs_seq.NEXTVAL, ?, ?, 'USER', ?, ?, SYSDATE)";

        try {
            conn = DBConnection.getInstance().getConnection();
            conn.setAutoCommit(false);

            // 1. 계정 상태 변경 ('N' 또는 'Y')
            pstmt = conn.prepareStatement(sqlStatus);
            pstmt.setString(1, status);
            pstmt.setString(2, targetUserId);
            int updated = pstmt.executeUpdate();
            pstmt.close();

            if (updated > 0) {
                // 2. 활동 로그 기록
                String actionCode = "N".equals(status) ? "USER_DEACTIVATE" : "USER_ACTIVATE";
                String desc = "N".equals(status) ? "계정 비활성화(N) 처리" : "계정 재활성화(Y) 처리";

                pstmt = conn.prepareStatement(sqlLog);
                pstmt.setString(1, adminId);
                pstmt.setString(2, actionCode);
                pstmt.setString(3, targetUserId);
                pstmt.setString(4, desc);
                pstmt.executeUpdate();

                conn.commit();
                result = true;
            } else {
                conn.rollback();
            }
        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
        } finally {
            try { if (conn != null) conn.setAutoCommit(true); } catch (SQLException e) { e.printStackTrace(); }
            try { if (pstmt != null) pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
            try { if (conn != null) conn.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
        return result;
    }

    // 권한 변경


    // 마지막 로그인 시간 갱신

}