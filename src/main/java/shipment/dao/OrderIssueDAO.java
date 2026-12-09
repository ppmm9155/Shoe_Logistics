package shipment.dao;

import java.sql.*;
import common.DBConnection;
import shipment.bean.OrderIssueBean;

public class OrderIssueDAO {

    private static final OrderIssueDAO instance = new OrderIssueDAO();

    private OrderIssueDAO() {
    }

    public static OrderIssueDAO getInstance() {
        return instance;
    }

    // 업무 문제 등록

    // 업무 문제 목록 조회

    // 업무 문제 상세 조회

    // 중복 업무 문제 검사
    
	// 미해결 업무 문제 존재 여부 확인
	public boolean hasUnresolvedIssue(long po_id) {

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		// 조회 실패 시에도 입고 확정을 차단하기 위해 true로 초기화
		boolean flag = true;

		String sql = "select count(*) from order_issues " + "where po_id = ? "
				+ "and issue_status in ('open', 'in_progress')";


		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);

			pstmt.setLong(1, po_id);

			rs = pstmt.executeQuery();

			if (rs.next()) {
				flag = rs.getLong(1) > 0;
			}

		} catch (Exception e) {
			e.printStackTrace();

		} finally {
			try {
				if (rs != null) {
					rs.close();
				}
				if (pstmt != null) {
					pstmt.close();
				}
				if (conn != null) {
					conn.close();
				}
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return flag;

	} // hasUnresolvedIssue

    // 업무 문제 상태 변경

    // 업무 문제 해결 처리

    // 납품 지연 확인

}