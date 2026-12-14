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

    
    // 로그인 검사, 로그인 시각 및 활동 로그 저장
    public UserBean UserLogin(String user_id, String user_pw) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        UserBean ub = null;
        boolean oldAutoCommit = true;
        boolean transactionEnded = false;
        String sql = "select u.user_id, u.permission, u.status, "
                   + "u.created_at, sysdate as last_login_at "
                   + "from users u where u.user_id = ? and u.user_pw = ? "
                   + "and u.status = 'Y' "
                   + "and (u.permission = 1 "
                   + "or (u.permission = 2 and exists (select 1 from supply_manager sm "
                   + "where sm.user_id = u.user_id)) "
                   + "or (u.permission = 3 and exists (select 1 from storage_manager stm "
                   + "where stm.user_id = u.user_id))) "
                   + "for update of u.last_login_at";

        if (user_id == null || user_id.isBlank() || user_pw == null || user_pw.isBlank()) {
            return null;
        }

        try {
            conn = DBConnection.getInstance().getConnection();
            oldAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);
            pstmt.setString(2, user_pw);
            rs = pstmt.executeQuery();

            if (!rs.next()) {
                conn.rollback();
                transactionEnded = true;
                return null;
            }
            ub = makeUserBean(rs);
            rs.close();
            rs = null;
            pstmt.close();
            pstmt = null;

            sql = "update users set last_login_at = ? where user_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setTimestamp(1, ub.getLast_login_at());
            pstmt.setString(2, user_id);

            if (pstmt.executeUpdate() != 1) {
                throw new SQLException("마지막 로그인 시각 저장 실패");
            }
            if (ActivityLogDAO.getInstance().insertActivityLog(conn, user_id, "LOGIN",
                    "USER", user_id, "로그인 성공") != 1) {
                throw new SQLException("로그인 활동 로그 저장 실패");
            }
            conn.commit();
            transactionEnded = true;

        } catch (SQLException | RuntimeException e) {
            e.printStackTrace();
            ub = null;
            if (conn != null) {
                try {
                    conn.rollback();
                    transactionEnded = true;
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }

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
                    try {
                        if (transactionEnded) {
                            conn.setAutoCommit(oldAutoCommit);
                        }
                    } finally {
                        conn.close();
                    }
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return ub;
    } //UserLogin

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

    // 사용자 검색 결과 전체 건수
    public int getUserCount(
            String keyword, String permission, String status){

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        int count = -1;

        String sql = "select count(*) as cnt "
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

            if(rs.next()){
                count = rs.getInt("cnt");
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
        return count;
    }

    // 사용자 목록 페이지 조회
    public ArrayList<UserBean> searchUser(
            String keyword, String permission, String status, int startRow, int endRow){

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

        sql += "order by u.created_at desc, u.user_id asc";

        try{
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement("select * from (select rownum as rank, t.* from ("
                + sql + ") t) where rank between ? and ? order by rank");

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

            pstmt.setInt(idx++, startRow);
            pstmt.setInt(idx, endRow);
            rs = pstmt.executeQuery();

            while(rs.next()){
                UserBean ub = makeUserBean(rs);
                lists.add(ub);
            }

        }catch(SQLException | NumberFormatException e){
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
                          StorageManagerBean stmb, String admin_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        int cnt = -1;
        boolean oldAutoCommit = true;
        boolean transactionEnded = false;

        if (ub == null || udb == null || admin_id == null || admin_id.isBlank()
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

            // 등록을 요청한 관리자의 현재 권한 확인
            String sql = "select user_id from users "
                       + "where user_id = ? and permission = 1 and status = 'Y' for update";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, admin_id);
            rs = pstmt.executeQuery();
            if (!rs.next()) {
                conn.rollback();
                transactionEnded = true;
                return -1;
            }
            rs.close();
            rs = null;
            pstmt.close();
            pstmt = null;

            // 공급업체 활성 상태 확인
            if (ub.getPermission() == 2) {

                if (smb == null
                        || !ub.getUser_id().equals(smb.getUser_id())) {

                    conn.rollback();
                    transactionEnded = true;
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
                    transactionEnded = true;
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
                    transactionEnded = true;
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
                    transactionEnded = true;
                    return -1;
                }

                rs.close();
                rs = null;
                pstmt.close();
                pstmt = null;
            }

            // 사용자 계정 등록
            sql = "insert into users "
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

            // 계정·상세정보·소속과 같은 트랜잭션에 활동 기록 저장
            if (ActivityLogDAO.getInstance().insertActivityLog(conn, admin_id, "USER_CREATE",
                    "USER", ub.getUser_id(), "사용자 등록 (권한 " + ub.getPermission() + ")") != 1) {
                throw new SQLException("사용자 등록 활동 로그 저장 실패");
            }
            conn.commit();
            transactionEnded = true;
            cnt = 1;

        } catch (SQLException e) {
            e.printStackTrace();

            if (conn != null) {
                try {
                    conn.rollback();
                    transactionEnded = true;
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
                    try {
                        if (transactionEnded) {
                            conn.setAutoCommit(oldAutoCommit);
                        }
                    } finally {
                        conn.close();
                    }
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        } 

        return cnt;
    } //insertUser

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
    
    
    
    // 사용자 권한 및 소속 변경
    public int updateRole(String admin_id,String user_id,int permission,long supply_id,long storage_id) {
    	Connection conn = null;
        int cnt=-1;
        boolean oldAutoCommit=true;
        
        // 기본 유효성 검사
        if(admin_id == null || admin_id.isBlank()
            || user_id == null || user_id.isBlank()
            || permission < 1 || permission > 3){

            return 0;
        }//if
        
        // 본인의 권한 변경 방지
        if(admin_id.equals(user_id)){
            return -2;
        }//if
        
        // 권한별 소속 번호 확인
        if((permission == 1 && (supply_id != 0 || storage_id != 0))
            || (permission == 2 && (supply_id <= 0 || storage_id != 0))
            || (permission == 3 && (storage_id <= 0 || supply_id != 0))){

            return 0;
        }//if
        
        try{

            conn = DBConnection.getInstance().getConnection();
            oldAutoCommit = conn.getAutoCommit();
            
            // 트랜잭션 시작
            conn.setAutoCommit(false); 
            
            // 관리자와 대상 사용자를 같은 순서로 잠금
            String[] lockUserIds;
            
            if(admin_id.compareTo(user_id) < 0){
                lockUserIds = new String[]{admin_id, user_id};
            }else{
                lockUserIds = new String[]{user_id, admin_id};
            }
            String sql = "select user_id from users where user_id=? for update";
            
            for(String lockUserId : lockUserIds){

                try(PreparedStatement pstmt = conn.prepareStatement(sql)){
                    pstmt.setString(1, lockUserId);
                    try(ResultSet rs = pstmt.executeQuery()){
                        if(!rs.next()){
                            conn.rollback();
                            return 0;
                        } // if
                        
                    }
                }
            } // for
            
            
            // 관리자 권한 재확인
            sql = "select user_id from users where user_id=? and permission=1 and status='Y'";
            
            try(PreparedStatement pstmt = conn.prepareStatement(sql)){
                pstmt.setString(1, admin_id);
                try(ResultSet rs = pstmt.executeQuery()){
                    if(!rs.next()){
                        conn.rollback();
                        return -3;
                    } // if
                }
            }
            
            
            // 변경 대상 사용자의 기존 권한 확인
            int oldPermission = 0;

            sql = "select permission, status from users where user_id=?";
            try(PreparedStatement pstmt = conn.prepareStatement(sql)){
                pstmt.setString(1, user_id);
                try(ResultSet rs = pstmt.executeQuery()){
                    if(!rs.next() || !"Y".equals(rs.getString("status"))){
                        conn.rollback();
                        return 0;
                    } // if
                    oldPermission = rs.getInt("permission");
                }
            }
            
            
            // 변경할 공급업체 확인
            if(permission == 2){
                sql = "select status from suppliers where supply_id=? for update";
                try(PreparedStatement pstmt = conn.prepareStatement(sql)){
                    pstmt.setLong(1, supply_id);
                    try(ResultSet rs = pstmt.executeQuery()){
                        if(!rs.next() || !"ACTIVE".equals(rs.getString("status"))){
                            conn.rollback();
                            return 0;
                        } // if
                    }
                }
            }else if(permission == 3){  //  변경할 창고 확인
            
            	sql = "select status from storage where storage_id=? for update";
            	try(PreparedStatement pstmt = conn.prepareStatement(sql)){
                     pstmt.setLong(1, storage_id);
                     try(ResultSet rs = pstmt.executeQuery()){
                         
                    	 if(!rs.next() || !"Y".equals(rs.getString("status"))){
                             conn.rollback();
                             return 0;
                         } // if
                     
                     }
                 }
             }
            
            
            // 공급업체 권한이 아니라면 기존 공급업체 소속 삭제
            if(permission != 2){
                sql = "delete from supply_manager where user_id=?";
                try(PreparedStatement pstmt = conn.prepareStatement(sql)){
                    pstmt.setString(1, user_id);
                    pstmt.executeUpdate();
                }
            }

            
            // 창고 권한이 아니라면 기존 창고 소속 삭제
            if(permission != 3){
                sql = "delete from storage_manager where user_id=?";
                try(PreparedStatement pstmt = conn.prepareStatement(sql)){
                    pstmt.setString(1, user_id);
                    pstmt.executeUpdate();
                }
            }

            
            // 사용자 권한 변경
            sql = "update users set permission=? where user_id=?";
            try(PreparedStatement pstmt = conn.prepareStatement(sql)){
                pstmt.setInt(1, permission);
                pstmt.setString(2, user_id);

                if(pstmt.executeUpdate() != 1){
                    conn.rollback();
                    return -1;
                } // if
                
            }
            
            
            // 공급업체 소속 변경
            if(permission == 2){
            	int managerCnt = 0;
                sql = "update supply_manager set supply_id=? where user_id=?";

                try(PreparedStatement pstmt = conn.prepareStatement(sql)){
                    pstmt.setLong(1, supply_id);
                    pstmt.setString(2, user_id);
                    managerCnt = pstmt.executeUpdate();
                }
                
                
                // 기존 소속이 없으면 새로 등록
                if(managerCnt == 0){
                    sql = "insert into supply_manager (user_id, supply_id) values (?, ?)";

                    try(PreparedStatement pstmt = conn.prepareStatement(sql)){
                        pstmt.setString(1, user_id);
                        pstmt.setLong(2, supply_id);

                        if(pstmt.executeUpdate() != 1){
                            conn.rollback();
                            return -1;
                        } // if

                    }
                }
                
            }else if(permission == 3){ // 창고 소속 변경 
            	int managerCnt = 0;
                sql = "update storage_manager set storage_id=? where user_id=?";
                try(PreparedStatement pstmt = conn.prepareStatement(sql)){
                    pstmt.setLong(1, storage_id);
                    pstmt.setString(2, user_id);
                    managerCnt = pstmt.executeUpdate();
                }
                
                // 기존 소속이 없으면 새로 등록
                if(managerCnt == 0){
                    sql = "insert into storage_manager (user_id, storage_id) values (?, ?)";
                    try(PreparedStatement pstmt = conn.prepareStatement(sql)){
                        pstmt.setString(1, user_id);
                        pstmt.setLong(2, storage_id);

                        if(pstmt.executeUpdate() != 1){
                            conn.rollback();
                            return -1;
                        } // if
                    
                    }
                }
            }
                
            
            // 권한 변경 활동 로그 등록
            sql = "insert into activity_logs\r\n"
                + " (log_id, user_id, action, target_type, target_id, description, created_at)\r\n"
                + " values (activity_logs_seq.nextval, ?, ?, ?, ?, ?, sysdate)";

            try(PreparedStatement pstmt = conn.prepareStatement(sql)){

                pstmt.setString(1, admin_id);
                pstmt.setString(2, "USER_ROLE_UPDATE");
                pstmt.setString(3, "USER");
                pstmt.setString(4, user_id);
                pstmt.setString(5, "권한 변경: " + oldPermission + " -> " + permission + ", 공급업체 번호: " + supply_id
                        			+ ", 창고 번호: " + storage_id);
                
                if(pstmt.executeUpdate() != 1){
                    conn.rollback();
                    return -1;
                } // if
                
            }
            
            
            // 모든 작업 성공 시 DB 반영
            conn.commit();

            cnt = 1;

        }catch(SQLException | RuntimeException e){
            e.printStackTrace();
            if(conn != null){
                try{
                    conn.rollback();
                }catch(SQLException ex){
                    ex.printStackTrace();
                }
            } // if
            cnt = -1;
        }finally{

            if(conn != null){

                try{
                    conn.rollback();
                    conn.setAutoCommit(oldAutoCommit);
                }catch(SQLException e){
                    e.printStackTrace();
                }

                try{
                    conn.close();
                }catch(SQLException e){
                    e.printStackTrace();
                }
            }
        }

        return cnt;
                
    }//updateRole

    // 공급업체 담당자 계정 목록
    public ArrayList<UserBean> showSupplier() {
        ArrayList<UserBean> lists = new ArrayList<UserBean>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "select user_id from users where permission = 2 and status = 'Y' order by user_id";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                UserBean bean = new UserBean();
                bean.setUser_id(rs.getString(1));
                lists.add(bean);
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
}
