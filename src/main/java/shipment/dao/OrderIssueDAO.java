package shipment.dao;
import common.IssueStatusUtil;

import java.sql.*;
import java.util.ArrayList;

import common.DBConnection;
import purchase.bean.PurchaseOrderBean;
import shipment.bean.OrderIssueBean;

public class OrderIssueDAO {

	private static final OrderIssueDAO instance = new OrderIssueDAO();

	private OrderIssueDAO() {
	}

	public static OrderIssueDAO getInstance() {
		return instance;
	}

	// 접근 범위 조건 (발주 별칭 po 필요, ? 자리에 로그인 아이디)
	// 관리자: 전체 / 공급업체: 자기 업체 발주 / 창고: 자기 창고 발주
	private static final String ACCESS_COND =
			"exists (select 1 from users u "
			+ "where u.user_id = ? and u.status = 'Y' and ("
			+ "u.permission = 1 "
			+ "or (u.permission = 2 and exists (select 1 from supply_manager sm "
			+ "where sm.user_id = u.user_id and sm.supply_id = po.supply_id)) "
			+ "or (u.permission = 3 and exists (select 1 from storage_manager stm "
			+ "where stm.user_id = u.user_id and stm.storage_id = po.storage_id))))";

	// ===================== 조회 =====================

	// 업무 문제 목록 (내 알림 읽음 여부 포함, 안 읽은 것 먼저)
	public ArrayList<OrderIssueBean> selectIssueList(String userId) {
		ArrayList<OrderIssueBean> lists = new ArrayList<OrderIssueBean>();

		String sql = "select oi.issue_id, oi.po_id, oi.issue_type, oi.title, oi.issue_status, "
				+ "oi.reported_by, oi.detected_at, oi.resolved_at, n.is_read "
				+ "from order_issues oi "
				+ "join purchase_orders po on oi.po_id = po.po_id "
				+ "left join notifications n on n.issue_id = oi.issue_id and n.user_id = ? "
				+ "where " + ACCESS_COND + " "
				+ "order by case when n.is_read = 'N' then 0 else 1 end, oi.issue_id desc";

		try (Connection conn = DBConnection.getInstance().getConnection();
				PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setString(1, userId);
			pstmt.setString(2, userId);

			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					OrderIssueBean bean = new OrderIssueBean();
					bean.setIssue_id(rs.getLong("issue_id"));
					bean.setPo_id(rs.getLong("po_id"));
					bean.setIssue_type(rs.getString("issue_type"));
					bean.setTitle(rs.getString("title"));
					bean.setIssue_status(rs.getString("issue_status"));
					bean.setReported_by(rs.getString("reported_by"));
					bean.setDetected_at(rs.getTimestamp("detected_at"));
					bean.setResolved_at(rs.getTimestamp("resolved_at"));
					bean.setIs_read(rs.getString("is_read"));
					lists.add(bean);
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return lists;
	}

	// 업무 문제 상세 (권한 없으면 null)
	public OrderIssueBean selectIssueDetail(long issueId, String userId) {
		String sql = "select oi.*, po.order_status, po.order_quantity, po.expected_at, "
				+ "p.product_name, sp.supply_name, st.storage_name "
				+ "from order_issues oi "
				+ "join purchase_orders po on oi.po_id = po.po_id "
				+ "join products p   on po.product_id = p.product_id "
				+ "join suppliers sp on po.supply_id = sp.supply_id "
				+ "join storage st   on po.storage_id = st.storage_id "
				+ "where oi.issue_id = ? and " + ACCESS_COND;

		try (Connection conn = DBConnection.getInstance().getConnection();
				PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setLong(1, issueId);
			pstmt.setString(2, userId);

			try (ResultSet rs = pstmt.executeQuery()) {
				if (rs.next()) {
					OrderIssueBean bean = new OrderIssueBean();
					bean.setIssue_id(rs.getLong("issue_id"));
					bean.setPo_id(rs.getLong("po_id"));
					bean.setIssue_type(rs.getString("issue_type"));
					bean.setTitle(rs.getString("title"));
					bean.setReported_by(rs.getString("reported_by"));
					bean.setDescription(rs.getString("description"));
					bean.setIssue_status(rs.getString("issue_status"));
					bean.setDetected_at(rs.getTimestamp("detected_at"));
					bean.setResolved_by(rs.getString("resolved_by"));
					bean.setResolution(rs.getString("resolution"));
					bean.setResolved_at(rs.getTimestamp("resolved_at"));

					bean.setOrder_status(rs.getString("order_status"));
					bean.setOrder_quantity(rs.getLong("order_quantity"));
					bean.setExpected_at(rs.getTimestamp("expected_at"));
					bean.setProduct_name(rs.getString("product_name"));
					bean.setSupply_name(rs.getString("supply_name"));
					bean.setStorage_name(rs.getString("storage_name"));
					return bean;
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return null;
	}

	// 신고 가능한 발주 (내 범위 + 진행 중이거나 입고된 발주)
	public ArrayList<PurchaseOrderBean> selectReportableOrders(String userId) {
		ArrayList<PurchaseOrderBean> lists = new ArrayList<PurchaseOrderBean>();

		String sql = "select po.po_id, po.order_status from purchase_orders po "
				+ "where po.order_status in ('APPROVED', 'PREPARING', 'SHIPPED', 'RECEIVED') "
				+ "and " + ACCESS_COND + " "
				+ "order by po.po_id desc";

		try (Connection conn = DBConnection.getInstance().getConnection();
				PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setString(1, userId);

			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					PurchaseOrderBean bean = new PurchaseOrderBean();
					bean.setPo_id(rs.getLong("po_id"));
					bean.setOrder_status(rs.getString("order_status"));
					lists.add(bean);
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return lists;
	}

	// 안 읽은 알림 개수 (메뉴 표시용)
	public int countUnread(String userId) {
		String sql = "select count(*) from notifications where user_id = ? and is_read = 'N'";

		try (Connection conn = DBConnection.getInstance().getConnection();
				PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setString(1, userId);

			try (ResultSet rs = pstmt.executeQuery()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return 0;
	}

	// 알림 읽음 처리 (상세 화면 진입 시)
	public int markRead(long issueId, String userId) {
		String sql = "update notifications set is_read = 'Y', read_at = sysdate "
				+ "where user_id = ? and issue_id = ? and is_read = 'N'";

		try (Connection conn = DBConnection.getInstance().getConnection();
				PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setString(1, userId);
			pstmt.setLong(2, issueId);
			return pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return 0;
	}

	// ===================== 트랜잭션 =====================

	// 업무 문제 등록 + 관련 사용자 알림 (반환: 새 issue_id)
	public long insertIssueTrans(OrderIssueBean bean, String userId) throws SQLException {
		try (Connection conn = DBConnection.getInstance().getConnection()) {
			conn.setAutoCommit(false);
			try {
				if (!canAccessOrder(conn, bean.getPo_id(), userId))
					throw new SQLException("접근 권한 없음");

				long issueId = nextIssueId(conn);

				String sql = "insert into order_issues "
						+ "(issue_id, po_id, issue_type, title, reported_by, description) "
						+ "values (?, ?, ?, ?, ?, ?)";

				try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
					pstmt.setLong(1, issueId);
					pstmt.setLong(2, bean.getPo_id());
					pstmt.setString(3, bean.getIssue_type());
					pstmt.setString(4, bean.getTitle());
					pstmt.setString(5, userId);
					pstmt.setString(6, bean.getDescription());

					if (pstmt.executeUpdate() != 1)
						throw new SQLException("업무 문제 등록 실패");
				}

				String message = "[발주 #" + bean.getPo_id() + "] "
						+ IssueStatusUtil.typeName(bean.getIssue_type()) + " 신고: "
						+ cut(bean.getTitle(), 100);

				// 관리자 + 해당 발주의 공급업체·창고 담당자 (신고자 본인 제외)
				for (String target : getNotifyTargets(conn, bean.getPo_id())) {
					if (!target.equals(userId)) {
						insertNotification(conn, target, issueId, message);
					}
				}

				conn.commit();
				return issueId;

			} catch (SQLException | RuntimeException e) {
				conn.rollback();
				throw e;
			}
		}
	}

	// 처리 시작 (OPEN -> IN_PROGRESS, 관리자)
	public void startIssueTrans(long issueId, String adminId) throws SQLException {
		try (Connection conn = DBConnection.getInstance().getConnection()) {
			conn.setAutoCommit(false);
			try {
				if (!isActiveAdmin(conn, adminId))
					throw new SQLException("관리자 권한 없음");

				String sql = "update order_issues set issue_status = 'IN_PROGRESS' "
						+ "where issue_id = ? and issue_status = 'OPEN'";

				try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
					pstmt.setLong(1, issueId);
					if (pstmt.executeUpdate() != 1)
						throw new SQLException("처리 시작 실패 (접수 상태 아님)");
				}

				conn.commit();
			} catch (SQLException | RuntimeException e) {
				conn.rollback();
				throw e;
			}
		}
	}

	// 해결 처리 (OPEN / IN_PROGRESS -> RESOLVED, 관리자) + 신고자 알림
	public void resolveIssueTrans(long issueId, String resolution, String adminId) throws SQLException {
		try (Connection conn = DBConnection.getInstance().getConnection()) {
			conn.setAutoCommit(false);
			try {
				if (!isActiveAdmin(conn, adminId))
					throw new SQLException("관리자 권한 없음");

				// 신고자·발주·제목 조회 + 행 잠금
				long poId = 0;
				String title = null;
				String reporter = null;

				String sql = "select po_id, title, reported_by from order_issues "
						+ "where issue_id = ? for update";

				try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
					pstmt.setLong(1, issueId);
					try (ResultSet rs = pstmt.executeQuery()) {
						if (!rs.next())
							throw new SQLException("업무 문제 없음");
						poId = rs.getLong("po_id");
						title = rs.getString("title");
						reporter = rs.getString("reported_by");
					}
				}

				sql = "update order_issues set issue_status = 'RESOLVED', "
						+ "resolved_by = ?, resolution = ?, resolved_at = sysdate "
						+ "where issue_id = ? and issue_status in ('OPEN', 'IN_PROGRESS')";

				try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
					pstmt.setString(1, adminId);
					pstmt.setString(2, resolution);
					pstmt.setLong(3, issueId);
					if (pstmt.executeUpdate() != 1)
						throw new SQLException("해결 처리 실패 (이미 해결됨)");
				}

				// 신고자 알림 (알림은 사용자·이슈당 1개라 없을 때만)
				if (reporter != null && !reporter.equals(adminId)
						&& !hasNotification(conn, reporter, issueId)) {
					String message = "[발주 #" + poId + "] 신고하신 문제가 해결되었습니다: "
							+ cut(title, 100);
					insertNotification(conn, reporter, issueId, message);
				}

				conn.commit();
			} catch (SQLException | RuntimeException e) {
				conn.rollback();
				throw e;
			}
		}
	}

	// ===================== 내부 도우미 =====================

	private boolean canAccessOrder(Connection conn, long poId, String userId) throws SQLException {
		String sql = "select 1 from purchase_orders po where po.po_id = ? and " + ACCESS_COND;

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setLong(1, poId);
			pstmt.setString(2, userId);
			try (ResultSet rs = pstmt.executeQuery()) {
				return rs.next();
			}
		}
	}

	private boolean isActiveAdmin(Connection conn, String userId) throws SQLException {
		String sql = "select 1 from users where user_id = ? and status = 'Y' and permission = 1";

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setString(1, userId);
			try (ResultSet rs = pstmt.executeQuery()) {
				return rs.next();
			}
		}
	}

	private long nextIssueId(Connection conn) throws SQLException {
		try (PreparedStatement pstmt = conn.prepareStatement("select order_issues_seq.nextval from dual");
				ResultSet rs = pstmt.executeQuery()) {
			rs.next();
			return rs.getLong(1);
		}
	}

	// 알림 대상: 활성 관리자 + 해당 발주의 공급업체·창고 담당자
	private ArrayList<String> getNotifyTargets(Connection conn, long poId) throws SQLException {
		ArrayList<String> targets = new ArrayList<String>();

		String sql = "select u.user_id from users u "
				+ "where u.status = 'Y' and u.permission = 1 "
				+ "union "
				+ "select sm.user_id from supply_manager sm "
				+ "join users u on u.user_id = sm.user_id "
				+ "join purchase_orders po on po.supply_id = sm.supply_id "
				+ "where po.po_id = ? and u.status = 'Y' "
				+ "union "
				+ "select stm.user_id from storage_manager stm "
				+ "join users u on u.user_id = stm.user_id "
				+ "join purchase_orders po on po.storage_id = stm.storage_id "
				+ "where po.po_id = ? and u.status = 'Y'";

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setLong(1, poId);
			pstmt.setLong(2, poId);
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					targets.add(rs.getString(1));
				}
			}
		}
		return targets;
	}

	private boolean hasNotification(Connection conn, String userId, long issueId) throws SQLException {
		String sql = "select 1 from notifications where user_id = ? and issue_id = ?";

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setString(1, userId);
			pstmt.setLong(2, issueId);
			try (ResultSet rs = pstmt.executeQuery()) {
				return rs.next();
			}
		}
	}

	private void insertNotification(Connection conn, String userId, long issueId, String message) throws SQLException {
		String sql = "insert into notifications (notification_id, user_id, issue_id, message) "
				+ "values (notifications_seq.nextval, ?, ?, ?)";

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setString(1, userId);
			pstmt.setLong(2, issueId);
			pstmt.setString(3, message); 
			pstmt.executeUpdate();
		}
	}

	private String cut(String s, int max) {
		if (s == null) return "";
		return s.length() > max ? s.substring(0, max) + "…" : s;
	}
}