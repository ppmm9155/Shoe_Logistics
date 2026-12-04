package user.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import common.DBConnection;
import user.bean.UserBean;
import user.bean.UserDetailBean;
import user.bean.SupplyManagerBean;
import user.bean.StorageManagerBean;

public class UserDAO {

	public UserDAO() {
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

			if(rs.next()) {
				result = true;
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

		return result;
	}

	// 사용자 계정 정보 조회
	public UserBean getUser(String user_id) {

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		UserBean ub = null;

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "select user_id, permission, status, "
					+ "created_at, last_login_at "
					+ "from users where user_id=?";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, user_id);

			rs = pstmt.executeQuery();

			if(rs.next()) {

				ub = new UserBean();

				ub.setUser_id(rs.getString("user_id"));
				ub.setPermission(rs.getInt("permission"));
				ub.setStatus(rs.getString("status"));
				ub.setCreated_at(rs.getTimestamp("created_at"));
				ub.setLast_login_at(rs.getTimestamp("last_login_at"));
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

		return ub;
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

		if(ub == null || udb == null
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
			if(ub.getPermission() == 2) {

				if(smb == null
						|| !ub.getUser_id().equals(smb.getUser_id())) {

					conn.rollback();
					return -1;
				}

				String checkSql = "select supply_id from suppliers "
						+ "where supply_id=? and status='ACTIVE'";

				pstmt = conn.prepareStatement(checkSql);
				pstmt.setLong(1, smb.getSupply_id());

				rs = pstmt.executeQuery();

				if(!rs.next()) {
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

			// 창고 활성 상태 확인
			else if(ub.getPermission() == 3) {

				if(stmb == null
						|| !ub.getUser_id().equals(stmb.getUser_id())) {

					conn.rollback();
					return -1;
				}

				String checkSql = "select storage_id from storage "
						+ "where storage_id=? and status='Y'";

				pstmt = conn.prepareStatement(checkSql);
				pstmt.setLong(1, stmb.getStorage_id());

				rs = pstmt.executeQuery();

				if(!rs.next()) {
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
			if(ub.getPermission() == 2) {

				sql = "insert into supply_manager "
						+ "(user_id, supply_id) values (?, ?)";

				pstmt = conn.prepareStatement(sql);

				pstmt.setString(1, smb.getUser_id());
				pstmt.setLong(2, smb.getSupply_id());

				pstmt.executeUpdate();

				pstmt.close();
				pstmt = null;
			}

			// 창고 담당자 등록
			else if(ub.getPermission() == 3) {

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

		} catch(SQLException e) {
			e.printStackTrace();

			if(conn != null) {
				try {
					conn.rollback();
				} catch(SQLException ex) {
					ex.printStackTrace();
				}
			}

			if(e.getErrorCode() == 1) {
				cnt = 0;
			}
			else {
				cnt = -1;
			}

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
				if(conn != null) {
					conn.setAutoCommit(oldAutoCommit);
					conn.close();
				}
			} catch(SQLException e) {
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

		try {
			conn = DBConnection.getInstance().getConnection();

			oldAutoCommit = conn.getAutoCommit();
			conn.setAutoCommit(false);

			// 관리자 권한 재확인
			String sql = "select user_id from users "
					+ "where user_id=? and permission=1 and status='Y'";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, admin_id);

			rs = pstmt.executeQuery();

			if(!rs.next()) {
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

			// 계정 비활성화
			sql = "update users set status='N' "
					+ "where user_id=? and status='Y'";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, user_id);

			cnt = pstmt.executeUpdate();

			pstmt.close();
			pstmt = null;

			if(cnt == 0) {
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

		} catch(SQLException e) {
			e.printStackTrace();

			if(conn != null) {
				try {
					conn.rollback();
				} catch(SQLException ex) {
					ex.printStackTrace();
				}
			}

			cnt = -1;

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
				if(conn != null) {
					conn.setAutoCommit(oldAutoCommit);
					conn.close();
				}
			} catch(SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}
}