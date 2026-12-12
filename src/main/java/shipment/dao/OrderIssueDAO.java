package shipment.dao;

import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.ArrayList;

import common.DBConnection;
import common.IssueStatusUtil;
import purchase.bean.PurchaseOrderBean;
import purchase.dao.PurchaseOrderDAO;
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
				+ "p.product_name, sp.supply_name, st.storage_name, "
				+ "(select max(s.shipment_id) from shipments s where s.po_id = po.po_id) as shipment_id "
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
					bean.setShipment_id(rs.getLong("shipment_id"));   // 배송 없으면 0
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
	// 배송 문제: 진행 중인 배송(SHIPPING/DELIVERED)을 PROBLEM으로 함께 변경
	public long insertIssueTrans(OrderIssueBean bean, String userId) throws SQLException {
		try (Connection conn = DBConnection.getInstance().getConnection()) {
			conn.setAutoCommit(false);
			try {
				if (!canAccessOrder(conn, bean.getPo_id(), userId))
					throw new SQLException("해당 발주에 대한 권한이 없습니다.");

				if (hasOpenIssue(conn, bean.getPo_id(), bean.getIssue_type()))
					throw new SQLException("같은 발주에 처리 중인 같은 유형의 문제가 이미 있습니다.");

				// 배송 문제 → 배송 상태도 PROBLEM으로
				if ("DELIVERY_PROBLEM".equals(bean.getIssue_type())) {
					if (markShipmentProblem(conn, bean.getPo_id()) != 1)
						throw new SQLException("배송 중이거나 배송 완료된 배송이 없어 배송 문제로 등록할 수 없습니다.");
				}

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
						throw new SQLException("업무 문제 등록에 실패했습니다.");
				}

				String message = "[발주 #" + bean.getPo_id() + "] "
						+ IssueStatusUtil.typeName(bean.getIssue_type()) + " 신고: "
						+ cut(bean.getTitle(), 100);

				notifyUsers(conn, issueId, getNotifyTargets(conn, bean.getPo_id()), message, userId);

				conn.commit();
				return issueId;

			} catch (SQLException | RuntimeException e) {
				conn.rollback();
				throw e;
			}
		}
	}

	// 처리 시작 (OPEN -> IN_PROGRESS, 관리자) + 신고자에게 알림
	public void startIssueTrans(long issueId, String adminId) throws SQLException {
		try (Connection conn = DBConnection.getInstance().getConnection()) {
			conn.setAutoCommit(false);
			try {
				if (!isActiveAdmin(conn, adminId))
					throw new SQLException("관리자만 처리할 수 있습니다.");

				long poId = 0;
				String title = null;
				String reporter = null;

				String sql = "select po_id, title, reported_by from order_issues "
						+ "where issue_id = ? for update";

				try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
					pstmt.setLong(1, issueId);
					try (ResultSet rs = pstmt.executeQuery()) {
						if (!rs.next())
							throw new SQLException("업무 문제를 찾을 수 없습니다.");
						poId = rs.getLong("po_id");
						title = rs.getString("title");
						reporter = rs.getString("reported_by");
					}
				}

				sql = "update order_issues set issue_status = 'IN_PROGRESS' "
						+ "where issue_id = ? and issue_status = 'OPEN'";

				try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
					pstmt.setLong(1, issueId);
					if (pstmt.executeUpdate() != 1)
						throw new SQLException("접수 상태인 문제만 처리를 시작할 수 있습니다.");
				}

				ArrayList<String> targets = new ArrayList<String>();
				if (reporter != null) targets.add(reporter);

				notifyUsers(conn, issueId, targets,
						"[발주 #" + poId + "] 관리자가 확인하고 처리 중입니다: " + cut(title, 100), adminId);

				conn.commit();
			} catch (SQLException | RuntimeException e) {
				conn.rollback();
				throw e;
			}
		}
	}

	// 관리자 해결 처리
	// 납품 지연: 새 납품 예정일 필수 → 발주 예정일 실제 변경
	// 배송 문제: 재배송 등록·배송 취소 시 자동 해결되므로 여기서 처리 불가
	public void resolveIssueTrans(long issueId, String resolution, Timestamp newExpected,
			String adminId) throws SQLException {
		try (Connection conn = DBConnection.getInstance().getConnection()) {
			conn.setAutoCommit(false);
			try {
				if (!isActiveAdmin(conn, adminId))
					throw new SQLException("관리자만 해결 처리할 수 있습니다.");

				long poId = 0;
				String title = null;
				String type = null;

				String sql = "select po_id, title, issue_type from order_issues "
						+ "where issue_id = ? for update";

				try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
					pstmt.setLong(1, issueId);
					try (ResultSet rs = pstmt.executeQuery()) {
						if (!rs.next())
							throw new SQLException("업무 문제를 찾을 수 없습니다.");
						poId = rs.getLong("po_id");
						title = rs.getString("title");
						type = rs.getString("issue_type");
					}
				}

				if ("DELIVERY_PROBLEM".equals(type))
					throw new SQLException("배송 문제는 재배송 등록 또는 배송 취소 시 자동으로 해결됩니다.");

				String finalResolution = resolution;
				String extra = "";

				// 납품 지연: 발주 예정일 변경 (팀원 updateExpectedDate)
				if ("DELIVERY_DELAY".equals(type)) {
					if (newExpected == null)
						throw new SQLException("새 납품 예정일을 입력해 주세요.");

					if (PurchaseOrderDAO.getInstance().updateExpectedDate(conn, poId, newExpected) != 1)
						throw new SQLException("납품 예정일을 변경할 수 없는 발주 상태입니다.");

					String day = new SimpleDateFormat("yyyy-MM-dd").format(newExpected);
					finalResolution = "[납품 예정일 변경: " + day + "] " + resolution;
					extra = " (새 납품 예정일 " + day + ")";
				}

				sql = "update order_issues set issue_status = 'RESOLVED', "
						+ "resolved_by = ?, resolution = ?, resolved_at = sysdate "
						+ "where issue_id = ? and issue_status in ('OPEN', 'IN_PROGRESS')";

				try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
					pstmt.setString(1, adminId);
					pstmt.setString(2, finalResolution);
					pstmt.setLong(3, issueId);
					if (pstmt.executeUpdate() != 1)
						throw new SQLException("이미 해결된 문제입니다.");
				}

				notifyUsers(conn, issueId, getNotifyTargets(conn, poId),
						"[발주 #" + poId + "] 업무 문제 해결" + extra + ": " + cut(title, 100), adminId);

				conn.commit();
			} catch (SQLException | RuntimeException e) {
				conn.rollback();
				throw e;
			}
		}
	}

	// [배송 연동] 재배송 등록·배송 취소 시 해당 발주의 열린 배송 문제 자동 해결
	// ShipmentDAO의 트랜잭션 conn을 그대로 사용 (commit/rollback은 호출자)
	public int resolveDeliveryIssues(Connection conn, long poId, String actorId,
			String resolution) throws SQLException {

		ArrayList<Long> issueIds = new ArrayList<Long>();
		ArrayList<String> titles = new ArrayList<String>();

		String sql = "select issue_id, title from order_issues "
				+ "where po_id = ? and issue_type = 'DELIVERY_PROBLEM' "
				+ "and issue_status in ('OPEN', 'IN_PROGRESS') for update";

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setLong(1, poId);
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					issueIds.add(rs.getLong("issue_id"));
					titles.add(rs.getString("title"));
				}
			}
		}

		if (issueIds.isEmpty()) {
			return 0;
		}

		ArrayList<String> targets = getNotifyTargets(conn, poId);

		sql = "update order_issues set issue_status = 'RESOLVED', "
				+ "resolved_by = ?, resolution = ?, resolved_at = sysdate "
				+ "where issue_id = ?";

		for (int i = 0; i < issueIds.size(); i++) {
			try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
				pstmt.setString(1, actorId);
				pstmt.setString(2, resolution);
				pstmt.setLong(3, issueIds.get(i));
				pstmt.executeUpdate();
			}

			notifyUsers(conn, issueIds.get(i), targets,
					"[발주 #" + poId + "] 배송 문제 해결 (" + cut(resolution, 60) + "): "
					+ cut(titles.get(i), 100), actorId);
		}

		return issueIds.size();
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

	// 같은 발주·같은 유형의 미해결 문제가 있는지
	private boolean hasOpenIssue(Connection conn, long poId, String type) throws SQLException {
		String sql = "select 1 from order_issues where po_id = ? and issue_type = ? "
				+ "and issue_status in ('OPEN', 'IN_PROGRESS')";

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setLong(1, poId);
			pstmt.setString(2, type);
			try (ResultSet rs = pstmt.executeQuery()) {
				return rs.next();
			}
		}
	}

	// 진행 중인 배송(SHIPPING/DELIVERED)을 PROBLEM으로
	private int markShipmentProblem(Connection conn, long poId) throws SQLException {
		String sql = "update shipments set shipment_status = 'PROBLEM' "
				+ "where po_id = ? and shipment_status in ('SHIPPING', 'DELIVERED')";

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setLong(1, poId);
			return pstmt.executeUpdate();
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

	// 알림 보내기 (사용자·이슈당 1개라서 이미 있으면 내용 갱신 + 다시 안 읽음으로)
	private void notifyUsers(Connection conn, long issueId, ArrayList<String> targets,
			String message, String excludeId) throws SQLException {

		String updateSql = "update notifications set message = ?, is_read = 'N', "
				+ "read_at = null, created_at = sysdate "
				+ "where user_id = ? and issue_id = ?";

		String insertSql = "insert into notifications (notification_id, user_id, issue_id, message) "
				+ "values (notifications_seq.nextval, ?, ?, ?)";

		for (String target : targets) {
			if (target == null || target.equals(excludeId)) {
				continue;
			}

			int updated;
			try (PreparedStatement pstmt = conn.prepareStatement(updateSql)) {
				pstmt.setString(1, message);
				pstmt.setString(2, target);
				pstmt.setLong(3, issueId);
				updated = pstmt.executeUpdate();
			}

			if (updated == 0) {
				try (PreparedStatement pstmt = conn.prepareStatement(insertSql)) {
					pstmt.setString(1, target);
					pstmt.setLong(2, issueId);
					pstmt.setString(3, message);
					pstmt.executeUpdate();
				}
			}
		}
	}

	private String cut(String s, int max) {
		if (s == null) return "";
		return s.length() > max ? s.substring(0, max) + "…" : s;
	}

    // 업무 문제 등록
    public long insertIssue(Connection conn, long po_id,
            String issue_type, String title,
            String user_id, String description) throws SQLException {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        long issue_id = 0;
        int cnt = -1;

        // 업무 문제 번호 생성
        String sql = "select order_issues_seq.nextval from dual";

        try {
            pstmt = conn.prepareStatement(sql);

            rs = pstmt.executeQuery();

            if(rs.next()) {
                issue_id = rs.getLong(1);
            }

        } finally {
        	if(rs != null) {
        		rs.close();
        	}
        	if(pstmt != null) {
        		pstmt.close();
        	}
        }

        // 업무 문제 번호 생성 실패
        if(issue_id <= 0) {
            throw new SQLException("업무 문제 번호 생성 실패");
        }

        pstmt = null;

        // 업무 문제 등록
        sql = "insert into order_issues ("
            + "issue_id, po_id, issue_type, title, "
            + "reported_by, description, issue_status, detected_at) "
            + "values (?, ?, ?, ?, ?, ?, 'OPEN', sysdate)";

        try {
            pstmt = conn.prepareStatement(sql);

            pstmt.setLong(1, issue_id);
            pstmt.setLong(2, po_id);
            pstmt.setString(3, issue_type);
            pstmt.setString(4, title);
            pstmt.setString(5, user_id);
            pstmt.setString(6, description);

            cnt = pstmt.executeUpdate();

            if(cnt != 1) {
                throw new SQLException("업무 문제 등록 실패");
            }

        } finally {
            if(pstmt != null) {
                pstmt.close();
            }
        }

        return issue_id;

    }//insertIssue


    // 중복 업무 문제 검사
    public boolean hasDuplicateIssue(Connection conn, 
    		long po_id, String issue_type) throws SQLException {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        boolean flag = false;

        String sql = "select count(*) from order_issues "
                   + "where po_id = ? "
                   + "and issue_type = ? "
                   + "and issue_status in ('OPEN', 'IN_PROGRESS')";

        try {
            pstmt = conn.prepareStatement(sql);

            pstmt.setLong(1, po_id);
            pstmt.setString(2, issue_type);

            rs = pstmt.executeQuery();

            if(rs.next()) {
                flag = rs.getLong(1) > 0;
            }

        } finally {
        	if(rs != null) {
        		rs.close();
        	}
        	if(pstmt != null) {
        		pstmt.close();
        	}
        }

        return flag;

    }//hasDuplicateIssue
    

	// 미해결 업무 문제 존재 여부 확인
	public boolean hasUnresolvedIssue(Connection conn,long po_id) throws SQLException{
		// 기존 Connection (계정접속한걸로) 사용함 또 Connection 만들고 계정접속 할필요가없음
		// 트랜잭션 처리함 이러면 해당 Connection 에서 계속 처리함
		
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		// 조회 실패 시에도 입고 확정을 차단하기 위해 true로 초기화
		boolean flag = true;

		String sql = "select count(*) from order_issues " + "where po_id = ? "
				+ "and issue_status in ('OPEN', 'IN_PROGRESS')";


		try {
			//계정접속을 또 할필요도없음 이미 하고나서 여기까지온거임
			/* conn = DBConnection.getInstance().getConnection(); */
			pstmt = conn.prepareStatement(sql);

			pstmt.setLong(1, po_id);

			rs = pstmt.executeQuery();

			if (rs.next()) {
				flag = rs.getLong(1) > 0;
			}
			
		} finally {
			try {
				if (rs != null) {
					rs.close();
				}
				if (pstmt != null) {
					pstmt.close();
				}
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return flag;

	} // hasUnresolvedIssue


}