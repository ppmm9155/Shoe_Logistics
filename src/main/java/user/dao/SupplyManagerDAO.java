package user.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import common.DBConnection;
import user.bean.SupplyManagerBean;

public class SupplyManagerDAO {

	public SupplyManagerBean selectByUserId(String user_id) {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		SupplyManagerBean bean = null;

		String sql = "SELECT * FROM supply_manager WHERE user_id = ?";

		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, user_id);
			rs = pstmt.executeQuery();

			if (rs.next()) {
				bean = new SupplyManagerBean();
				bean.setUser_id(rs.getString("user_id"));
				bean.setSupply_id(rs.getLong("supply_id"));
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
}