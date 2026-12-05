package masterdata.dao;

import java.sql.*;
import common.DBConnection;
import masterdata.bean.ProductBean;

public class ProductDAO {

	private static final ProductDAO instance = new ProductDAO();

	private ProductDAO() {
	}

	public static ProductDAO getInstance() {
		return instance;
	}

	// 상품 등록

	// 상품 목록 조회

	// 상품 상세 조회

	// 상품 정보 수정

	// 상품 검색

	// SKU 중복 검사

	// 상품 비활성화
	public int deactivateProduct(long product_id, String user_id) {

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		int cnt = -1;
		int permission = 0;

		long productSupplyId = 0;
		long managerSupplyId = 0;

		String userStatus = "";
		String productStatus = "";

		boolean oldAutoCommit = true;

		try {
			conn = DBConnection.getInstance().getConnection();
			
			oldAutoCommit = conn.getAutoCommit();
			conn.setAutoCommit(false);

			// 로그인 사용자 권한 확인
			String sql = "select permission, status "
					+ "from users where user_id=?";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, user_id);

			rs = pstmt.executeQuery();

			if(rs.next()) {
				permission = rs.getInt("permission");
				userStatus = rs.getString("status");
			}
			else {
				rs.close();
				rs = null;
				pstmt.close();
				pstmt = null;

				conn.rollback();
				return -2;
			}

			rs.close();
			rs = null;
			pstmt.close();
			pstmt = null;

			if(!"Y".equals(userStatus)
					|| (permission != 1 && permission != 2)) {

				conn.rollback();
				return -2;
			}

			// 상품 정보 확인
			sql = "select supply_id, status "
					+ "from products where product_id=?";

			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, product_id);

			rs = pstmt.executeQuery();

			if(rs.next()) {
				productSupplyId = rs.getLong("supply_id");
				productStatus = rs.getString("status");
			}
			else {
				rs.close();
				rs = null;
				pstmt.close();
				pstmt = null;

				conn.rollback();
				return 0;
			}
			rs.close();
			rs = null;
			pstmt.close();
			pstmt = null;

			if(!"Y".equals(productStatus)) {
				conn.rollback();
				return 0;
			}

			// 공급업체 소속 확인
			if(permission == 2) {

				sql = "select supply_id "
						+ "from supply_manager where user_id=?";

				pstmt = conn.prepareStatement(sql);
				pstmt.setString(1, user_id);

				rs = pstmt.executeQuery();

				if(rs.next()) {
					managerSupplyId = rs.getLong("supply_id");
				}
				else {
					rs.close();
					rs = null;
					pstmt.close();
					pstmt = null;

					conn.rollback();
					return -2;
				}
				rs.close();
				rs = null;
				pstmt.close();
				pstmt = null;

				// 본인 업체의 상품인지 확인
				if(productSupplyId != managerSupplyId) {
					conn.rollback();
					return -2;
				}
			}

			// 상품 비활성화
			if(permission == 1) {

				sql = "update products "
						+ "set status='N' "
						+ "where product_id=? and status='Y'";

				pstmt = conn.prepareStatement(sql);
				pstmt.setLong(1, product_id);
			}
			else {
				sql = "update products "
						+ "set status='N' "
						+ "where product_id=? and status='Y' "
						+ "and supply_id=?";

				pstmt = conn.prepareStatement(sql);
				pstmt.setLong(1, product_id);
				pstmt.setLong(2, managerSupplyId);

			}

			cnt = pstmt.executeUpdate();

			if(cnt == 1) {
				conn.commit();
			}
			else {
				conn.rollback();
				cnt = 0;
			}
		} catch(SQLException e) {
			e.printStackTrace();
			try {
				if(conn != null) {
					conn.rollback();
				}
			} catch(SQLException ex) {
				ex.printStackTrace();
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