package user.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import common.DBConnection;
import user.bean.UserBean;
import user.bean.UserDetailBean;
import user.bean.SupplyManagerBean;
import user.bean.StorageManagerBean;

public class UserDAO {

    private static UserDAO dao;

    private UserDAO() {
    }

    public static UserDAO getInstance() {
        if (dao == null) {
            dao = new UserDAO();
        }
        return dao;
    }

    // 조회 결과를 UserBean으로 변환
    public UserBean makeUserBean(ResultSet rs) throws SQLException {
        UserBean ub = new UserBean();

        ub.setUser_id(rs.getString("user_id"));
        ub.setPermission(rs.getInt("permission"));
        ub.setStatus(rs.getString("status"));
        ub.setCreated_at(rs.getTimestamp("created_at"));
        ub.setLast_login_at(rs.getTimestamp("last_login_at"));

        return ub;
    }

    
    // 로그인 검사
    public UserBean UserLogin(String user_id, String user_pw) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        UserBean ub = null;
        String sql = "select * from users "
                   + "where user_id=? and user_pw=? and status='Y'";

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
    }

    // 사용자 한 명 조회
    public UserBean getUser(String user_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        UserBean ub = null;
        String sql = "select user_id, permission, status, "
                   + "created_at, last_login_at "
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
    }

    // 사용자 목록 조회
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
    }
    
    // 사용자 검색
 // 사용자 검색
    public ArrayList<UserBean> searchUser(
            String keyword, String permission, String status){

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<UserBean> lists = new ArrayList<UserBean>();

        String sql = "select u.user_id, u.permission, u.status, "
                   + "u.created_at, u.last_login_at "
                   + "from users u "
                   + "left join users_detail ud "
                   + "on u.user_id = ud.user_id "
                   + "where 1=1 ";

        // 아이디 또는 이름 검색
        if(keyword != null && !keyword.isBlank()){
            sql += "and (u.user_id like ? or ud.name like ?) ";
        }

        // 권한별 검색
        if(permission != null && !permission.isBlank()){
            sql += "and u.permission=? ";
        }

        // 계정 상태별 검색
        if(status != null && !status.isBlank()){
            sql += "and u.status=? ";
        }

        sql += "order by u.created_at desc";

        try{
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);

            int idx = 1;

            // 검색어 설정
            if(keyword != null && !keyword.isBlank()){
                pstmt.setString(idx++, "%" + keyword.trim() + "%");
                pstmt.setString(idx++, "%" + keyword.trim() + "%");
            }

            // 권한 설정
            if(permission != null && !permission.isBlank()){
                pstmt.setInt(idx++, Integer.parseInt(permission));
            }

            // 계정 상태 설정
            if(status != null && !status.isBlank()){
                pstmt.setString(idx++, status);
            }

            rs = pstmt.executeQuery();

            while(rs.next()){
                UserBean ub = makeUserBean(rs);
                lists.add(ub);
            }

        }catch(SQLException | NumberFormatException e){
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

    // 관리자 계정 확인
    public boolean isAdmin(String user_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        boolean result = false;

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "select user_id from users "
                       + "where user_id=? and permission=1 and status='Y'";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                result = true;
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

        return result;
    }

    // 사용자 등록
    public int insertUser(UserBean ub, UserDetailBean udb,
                          SupplyManagerBean smb,
                          StorageManagerBean stmb) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        int cnt = -1;
        boolean oldAutoCommit = true;

        if (ub == null || udb == null
                || ub.getUser_id() == null || udb.getUser_id() == null
                || !ub.getUser_id().equals(udb.getUser_id())
                || ub.getUser_id().trim().equals("")
                || ub.getUser_pw() == null
                || ub.getUser_pw().trim().equals("")
                || ub.getPermission() < 1 || ub.getPermission() > 3) {

            return -1;
        }

        try {
            conn = DBConnection.getInstance().getConnection();

            oldAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);

            // 공급업체 활성 상태 확인
            if (ub.getPermission() == 2) {

                if (smb == null
                        || !ub.getUser_id().equals(smb.getUser_id())) {

                    conn.rollback();
                    return -1;
                }

                String checkSql = "select supply_id from suppliers "
                                + "where supply_id=? and status='ACTIVE'";

                pstmt = conn.prepareStatement(checkSql);
                pstmt.setLong(1, smb.getSupply_id());
                rs = pstmt.executeQuery();

                if (!rs.next()) {
                    rs.close();
                    rs = null;
                    pstmt.close();
                    pstmt = null;

                    conn.rollback();
                    return -1;
                }

                rs.close();
                rs = null;
                pstmt.close();
                pstmt = null;

            } else if (ub.getPermission() == 3) {
                // 창고 활성 상태 확인
                if (stmb == null
                        || !ub.getUser_id().equals(stmb.getUser_id())) {

                    conn.rollback();
                    return -1;
                }

                String checkSql = "select storage_id from storage "
                                + "where storage_id=? and status='Y'";

                pstmt = conn.prepareStatement(checkSql);
                pstmt.setLong(1, stmb.getStorage_id());
                rs = pstmt.executeQuery();

                if (!rs.next()) {
                    rs.close();
                    rs = null;
                    pstmt.close();
                    pstmt = null;

                    conn.rollback();
                    return -1;
                }

                rs.close();
                rs = null;
                pstmt.close();
                pstmt = null;
            }

            // 사용자 계정 등록
            String sql = "insert into users "
                       + "(user_id, user_pw, permission, status, created_at) "
                       + "values (?, ?, ?, 'Y', sysdate)";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, ub.getUser_id());
            pstmt.setString(2, ub.getUser_pw());
            pstmt.setInt(3, ub.getPermission());
            pstmt.executeUpdate();

            pstmt.close();
            pstmt = null;

            // 사용자 상세정보 등록
            sql = "insert into users_detail "
                + "(user_id, name, email, phone) "
                + "values (?, ?, ?, ?)";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, udb.getUser_id());
            pstmt.setString(2, udb.getName());
            pstmt.setString(3, udb.getEmail());
            pstmt.setString(4, udb.getPhone());
            pstmt.executeUpdate();

            pstmt.close();
            pstmt = null;

            // 공급업체 담당자 등록
            if (ub.getPermission() == 2) {
                sql = "insert into supply_manager "
                    + "(user_id, supply_id) values (?, ?)";

                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, smb.getUser_id());
                pstmt.setLong(2, smb.getSupply_id());
                pstmt.executeUpdate();

                pstmt.close();
                pstmt = null;

            } else if (ub.getPermission() == 3) {
                // 창고 담당자 등록
                sql = "insert into storage_manager "
                    + "(user_id, storage_id) values (?, ?)";

                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, stmb.getUser_id());
                pstmt.setLong(2, stmb.getStorage_id());
                pstmt.executeUpdate();

                pstmt.close();
                pstmt = null;
            }

            conn.commit();
            cnt = 1;

        } catch (SQLException e) {
            e.printStackTrace();

            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }

            if (e.getErrorCode() == 1) {
                cnt = 0;
            } else {
                cnt = -1;
            }

        } finally {
            try {
                if (rs != null) {
                	 rs.close();
                }
                if (pstmt != null) {
                	pstmt.close();
                }
                if (conn != null) {
                    conn.setAutoCommit(oldAutoCommit);
                    conn.close();
                }   
            } catch (SQLException e) {
                e.printStackTrace();
            }
        } 

        return cnt;
    }

    // 사용자 계정 비활성화
    public int deactivateUser(String user_id, String admin_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        int cnt = -1;
        boolean oldAutoCommit = true;

        if (user_id == null || user_id.isBlank()
                || admin_id == null || admin_id.isBlank()) {
            return -1;
        }

        if (user_id.equals(admin_id)) {
            return -2;
        }

        try {
            conn = DBConnection.getInstance().getConnection();

            oldAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);

            // 관리자와 대상 계정을 같은 순서로 잠가 동시 비활성화를 방지
            String[] lockUserIds;
            if (admin_id.compareTo(user_id) < 0) {
                lockUserIds = new String[] {admin_id, user_id};
            } else {
                lockUserIds = new String[] {user_id, admin_id};
            }

            String lockSql = "select user_id from users where user_id=? for update";
            for (String lockUserId : lockUserIds) {
                pstmt = conn.prepareStatement(lockSql);
                pstmt.setString(1, lockUserId);
                rs = pstmt.executeQuery();
                rs.next();

                rs.close();
                rs = null;
                pstmt.close();
                pstmt = null;
            }

            // 관리자 권한 재확인
            String sql = "select user_id from users "
                       + "where user_id=? and permission=1 and status='Y'";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, admin_id);
            rs = pstmt.executeQuery();

            if (!rs.next()) {
                rs.close();
                rs = null;
                pstmt.close();
                pstmt = null;

                conn.rollback();
                return -1;
            }

            rs.close();
            rs = null;
            pstmt.close();
            pstmt = null;

            // 잠금을 얻은 뒤 대상 계정의 현재 상태와 권한 확인
            sql = "select permission, status from users where user_id=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);
            rs = pstmt.executeQuery();

            if (!rs.next() || !"Y".equals(rs.getString("status"))) {
                conn.rollback();
                return 0;
            }

            int targetPermission = rs.getInt("permission");
            rs.close();
            rs = null;
            pstmt.close();
            pstmt = null;

            if (targetPermission == 1) {
                sql = "select count(*) as admin_count from users "
                    + "where permission=1 and status='Y'";
                pstmt = conn.prepareStatement(sql);
                rs = pstmt.executeQuery();
                rs.next();
                int adminCount = rs.getInt("admin_count");

                rs.close();
                rs = null;
                pstmt.close();
                pstmt = null;

                if (adminCount <= 1) {
                    conn.rollback();
                    return -3;
                }
            }

            // 계정 비활성화
            sql = "update users set status='N' "
                + "where user_id=? and status='Y'";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);
            cnt = pstmt.executeUpdate();

            pstmt.close();
            pstmt = null;

            if (cnt == 0) {
                conn.rollback();
                return 0;
            }

            // 활동 로그 등록
            sql = "insert into activity_logs "
                + "(log_id, user_id, action, target_type, "
                + "target_id, description, created_at) "
                + "values (activity_logs_seq.nextval, ?, ?, ?, ?, ?, sysdate)";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, admin_id);
            pstmt.setString(2, "USER_DEACTIVATE");
            pstmt.setString(3, "USER");
            pstmt.setString(4, user_id);
            pstmt.setString(5, "사용자 계정 비활성화");
            pstmt.executeUpdate();

            pstmt.close();
            pstmt = null;

            conn.commit();
            cnt = 1;

        } catch (SQLException e) {
            e.printStackTrace();

            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }

            cnt = -1;

        } finally {
            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }

            try {
                if (pstmt != null) {
                    pstmt.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }

            try {
                if (conn != null) {
                    conn.setAutoCommit(oldAutoCommit);
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }

            try {
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return cnt;
    }
    
    
    public int activateUser(String user_id){
    	Connection conn = null;
        PreparedStatement pstmt = null;
    	int cnt=-1;
    	String sql="update users set status='Y' where user_id=? and status='N'";
    	
    	try {
    		conn = DBConnection.getInstance().getConnection();
			pstmt=conn.prepareStatement(sql);
			pstmt.setString(1, user_id);
			cnt=pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
            try {
                if (pstmt != null)
                    pstmt.close();
                if (conn != null)
                    conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    	return cnt;
    } // 계정 활성화
}
