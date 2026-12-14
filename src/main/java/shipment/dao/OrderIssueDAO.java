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
		return selectIssueList(userId, false);
	}//selectIssueList

	public ArrayList<OrderIssueBean> selectIssueList(String userId, boolean unresolvedOnly) {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		ArrayList<OrderIssueBean> lists = new ArrayList<OrderIssueBean>();

		String sql = "select oi.issue_id, oi.po_id, oi.issue_type, oi.title, oi.issue_status, "
				+ "oi.reported_by, oi.detected_at, oi.resolved_at, n.is_read "
				+ "from order_issues oi "
				+ "join purchase_orders po on oi.po_id = po.po_id "
				+ "left join notifications n on n.issue_id = oi.issue_id and n.user_id = ? "
				+ "where " + ACCESS_COND + " "
				+ (unresolvedOnly ? "and oi.issue_status in ('OPEN', 'IN_PROGRESS') " : "")
				+ "order by case when n.is_read = 'N' then 0 else 1 end, oi.issue_id desc";

		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, userId);
			pstmt.setString(2, userId);
			rs = pstmt.executeQuery();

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
		} catch (SQLException e) {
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
		return lists;
	}//selectIssueList

	// 업무 문제 전체 건수
	public int getIssueCount(String userId, boolean unresolvedOnly) {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		int count = -1;

		String sql = "select count(*) as cnt from order_issues oi "
				+ "join purchase_orders po on oi.po_id = po.po_id "
				+ "left join notifications n on n.issue_id = oi.issue_id and n.user_id = ? "
				+ "where " + ACCESS_COND + " "
				+ (unresolvedOnly ? "and oi.issue_status in ('OPEN', 'IN_PROGRESS') " : "");

		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, userId);
			pstmt.setString(2, userId);
			rs = pstmt.executeQuery();

			if(rs.next()){
                count = rs.getInt("cnt");
            }
		} catch (SQLException e) {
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
		return count;
	}//getIssueCount

	// 업무 문제 페이지 조회
	public ArrayList<OrderIssueBean> selectIssueList(String userId, boolean unresolvedOnly, int startRow, int endRow) {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		ArrayList<OrderIssueBean> lists = new ArrayList<OrderIssueBean>();

		String sql = "select oi.issue_id, oi.po_id, oi.issue_type, oi.title, oi.issue_status, "
				+ "oi.reported_by, oi.detected_at, oi.resolved_at, n.is_read "
				+ "from order_issues oi "
				+ "join purchase_orders po on oi.po_id = po.po_id "
				+ "left join notifications n on n.issue_id = oi.issue_id and n.user_id = ? "
				+ "where " + ACCESS_COND + " "
				+ (unresolvedOnly ? "and oi.issue_status in ('OPEN', 'IN_PROGRESS') " : "")
				+ "order by case when n.is_read = 'N' then 0 else 1 end, oi.issue_id desc";

		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement("select * from (select rownum as rank, t.* from ("
                + sql + ") t) where rank between ? and ? order by rank");
			pstmt.setString(1, userId);
			pstmt.setString(2, userId);
			pstmt.setInt(3, startRow);
            pstmt.setInt(4, endRow);
            rs = pstmt.executeQuery();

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
		} catch (SQLException e) {
            e.printStackTrace();
            return null;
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
		return lists;
	}//selectIssueList

	// 업무 문제 상세 (권한 없으면 null)
	public OrderIssueBean selectIssueDetail(long issueId, String userId) {
		String sql = "select oi.*, po.order_status, po.order_quantity, po.expected_at, "
				+ "p.product_name, sp.supply_name, st.storage_name, po.supply_id, po.storage_id, "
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
					bean.setSupply_id(rs.getLong("supply_id"));
					bean.setStorage_id(rs.getLong("storage_id"));
					bean.setShipment_id(rs.getLong("shipment_id"));   // 배송 없으면 0
					return bean;
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return null;
	}

	// 신고 가능한 발주 (내 범위 + 미완료 발주)
	public ArrayList<PurchaseOrderBean> selectReportableOrders(String userId) {
		ArrayList<PurchaseOrderBean> lists = new ArrayList<PurchaseOrderBean>();

		String sql = "select po.po_id, po.order_status from purchase_orders po "
				+ "where po.order_status in ('REQUESTED', 'APPROVED', 'PREPARING', 'SHIPPED') "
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
    public int countUnread(String user_id) {
        return NotificationDAO.getInstance().countUnread(user_id);
    }//countUnread

    // 알림 읽음 처리 (상세 화면 진입 시)
    public int markRead(long issue_id, String user_id) {
        return NotificationDAO.getInstance().markRead(issue_id, user_id);
    }//markRead

    // ===================== 트랜잭션 =====================

    // 업무 문제 등록 + 관련 사용자 알림
    // 배송 문제: 진행 중인 배송(SHIPPING/DELIVERED)을 PROBLEM으로 함께 변경
    public long insertIssueTrans(OrderIssueBean bean, String user_id) throws SQLException {
        Connection conn = null;
        long issue_id = 0;
        boolean oldAutoCommit = true;
        boolean ended = false;
        if(bean == null || bean.getPo_id() <= 0
                || !validText(bean.getTitle(), 300) || !validText(bean.getDescription(), 3000)) {
            throw new SQLException("업무 문제 입력값을 확인하세요.");
        }

        long po_id = bean.getPo_id();
        String issue_type = bean.getIssue_type();
        PurchaseOrderDAO pdao = PurchaseOrderDAO.getInstance();

        try {
            conn = DBConnection.getInstance().getConnection();
            oldAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);

            // 계정 -> 발주 잠금 순서 (배송 및 입고와 공통)
            int permission = lockActor(conn, user_id);
            if(permission != 2 && permission != 3) {
                throw new SQLException("업무 문제 등록 권한이 없습니다.");
            }
            if(!pdao.lockPurchaseOrder(conn, po_id) || !canAccessOrder(conn, po_id, user_id)) {
                throw new SQLException("해당 발주에 대한 권한이 없습니다.");
            }
            if(!canReport(conn, po_id, issue_type, permission)) {
                throw new SQLException("현재 업무 상태에서 해당 문제를 등록할 수 없습니다.");
            }
            // 배송 문제 → 최신 유효 배송만 PROBLEM으로 변경
            if("DELIVERY_PROBLEM".equals(issue_type)) {
                if(markShipmentProblem(conn, po_id) != 1) {
                    throw new SQLException("배송 문제 상태 변경 실패");
                }
                // 재배송 중 다시 발생한 문제는 기존 미해결 문제에 연결
                issue_id = reportDeliveryProblem(conn, po_id, user_id,
                        bean.getTitle().trim(), bean.getDescription().trim());
            }else{
                if(hasDuplicateIssue(conn, po_id, issue_type)) {
                    throw new SQLException("같은 발주에 미해결 문제가 이미 있습니다.");
                }
                issue_id = insertIssue(conn, po_id, issue_type, bean.getTitle().trim(),
                        user_id, bean.getDescription().trim());
                String message = "[발주 #" + po_id + "] "
                        + IssueStatusUtil.typeName(issue_type) + " 신고: " + cut(bean.getTitle(), 100);
                if(NotificationDAO.getInstance().notifyIssue(conn, issue_id, message, null, user_id) <= 0) {
                    throw new SQLException("업무 문제 알림 등록 실패");
                }
                if(pdao.insertActivityLog(conn, user_id, "ISSUE_CREATE", "ORDER_ISSUE",
                        String.valueOf(issue_id), "업무 문제 등록: " + issue_type) != 1) {
                    throw new SQLException("활동 로그 등록 실패");
                }
            }
            conn.commit();
            ended = true;
        } catch(SQLException | RuntimeException e) {
            rollback(conn, e);
            ended = true;
            throw e;
        } finally {
            finish(conn, oldAutoCommit, ended);
        }
        return issue_id;
    }//insertIssueTrans

    // 처리 시작 (OPEN -> IN_PROGRESS, 관리자) + 신고자에게 알림
    public void startIssueTrans(long issue_id, String user_id) throws SQLException {
        changeIssueTrans(issue_id, null, null, user_id, false);
    }//startIssueTrans

    // 관리자 해결 처리
    // 납품 지연: 미도착 발주는 새 납품 예정일로 변경
    // 배송 문제: 실제 재배송 도착 또는 배송 취소 후 종료 조치 확인
    public void resolveIssueTrans(long issue_id, String resolution, Timestamp new_expected,
            String user_id) throws SQLException {
        if(!validText(resolution, 2900)) {
            throw new SQLException("해결 내용을 확인하세요.");
        }
        changeIssueTrans(issue_id, resolution.trim(), new_expected, user_id, true);
    }//resolveIssueTrans

    // 업무 문제 변경 및 알림을 한 트랜잭션에서 처리
    private void changeIssueTrans(long issue_id, String resolution, Timestamp new_expected,
            String user_id, boolean resolve) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean oldAutoCommit = true;
        boolean ended = false;
        long po_id = 0;
        PurchaseOrderDAO pdao = PurchaseOrderDAO.getInstance();

        if(issue_id <= 0) {
            throw new SQLException("업무 문제 번호를 확인하세요.");
        }

        try {
            conn = DBConnection.getInstance().getConnection();
            oldAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            if(!pdao.isValidActor(conn, user_id, 1, null)) {
                throw new SQLException("관리자만 처리할 수 있습니다.");
            }

            String sql = "select po_id from order_issues where issue_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, issue_id);
            rs = pstmt.executeQuery();
            if(rs.next()) {
                po_id = rs.getLong("po_id");
            }
            rs.close();
            rs = null;
            pstmt.close();
            pstmt = null;
            if(po_id <= 0 || !pdao.lockPurchaseOrder(conn, po_id)) {
                throw new SQLException("업무 문제를 찾을 수 없습니다.");
            }

            // 발주 잠금 이후 업무 문제 현재 상태 재검사
            sql = "select title, reported_by, issue_type, issue_status, detected_at "
                + "from order_issues where issue_id = ? and po_id = ? for update";
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, issue_id);
            pstmt.setLong(2, po_id);
            rs = pstmt.executeQuery();
            if(!rs.next()) {
                throw new SQLException("업무 문제를 찾을 수 없습니다.");
            }
            String title = rs.getString("title");
            String reporter = rs.getString("reported_by");
            String type = rs.getString("issue_type");
            String status = rs.getString("issue_status");
            Timestamp detected_at = rs.getTimestamp("detected_at");
            rs.close();
            rs = null;
            pstmt.close();
            pstmt = null;
            if(!"OPEN".equals(status) && !"IN_PROGRESS".equals(status)) {
                throw new SQLException("이미 해결된 업무 문제입니다.");
            }

            NotificationDAO ndao = NotificationDAO.getInstance();
            String action = "ISSUE_START";
            if(!resolve) {
                if(!"OPEN".equals(status)) {
                    throw new SQLException("접수 상태인 문제만 처리를 시작할 수 있습니다.");
                }
                sql = "update order_issues set issue_status = 'IN_PROGRESS' "
                    + "where issue_id = ? and issue_status = 'OPEN'";
                pstmt = conn.prepareStatement(sql);
                pstmt.setLong(1, issue_id);
                if(pstmt.executeUpdate() != 1) {
                    throw new SQLException("업무 문제 처리 시작 실패");
                }
                // 자동 감지 문제는 신고자가 없으므로 관련 담당자에게 알림
                ndao.notifyIssue(conn, issue_id, "[발주 #" + po_id
                        + "] 관리자가 처리 중입니다: " + cut(title, 100), reporter, user_id);
            }else{
                // 재배송 결정만으로는 해결하지 않음
                if("DELIVERY_PROBLEM".equals(type)
                        && !canResolveDelivery(conn, po_id, detected_at)) {
                    throw new SQLException("재배송 도착 또는 배송 취소 후 종료 조치를 확인하세요.");
                }
                if("RECEIPT_MISMATCH".equals(type)
                        && !canResolveReceipt(conn, po_id)) {
                    throw new SQLException("유효 배송 도착 또는 취소 후 조치를 확인하세요.");
                }

                // 납품 지연: 발주 예정일 변경 (팀원 updateExpectedDate)
                if("DELIVERY_DELAY".equals(type) && isDelayed(conn, po_id)) {
                    if(new_expected == null || new_expected.toLocalDateTime().toLocalDate()
                            .isBefore(java.time.LocalDate.now())) {
                        throw new SQLException("오늘 이후의 납품 예정일을 입력하세요.");
                    }
                    Timestamp old_expected = pdao.getExpectedDate(conn, po_id);
                    if(pdao.updateExpectedDate(conn, po_id, new_expected) != 1) {
                        throw new SQLException("납품 예정일을 변경할 수 없는 발주 상태입니다.");
                    }
                    resolution = "[납품 예정일 변경: "
                            + new SimpleDateFormat("yyyy-MM-dd").format(new_expected) + "] " + resolution;
                    if(pdao.insertActivityLog(conn, user_id, "EXPECTED_DATE_UPDATE", "PURCHASE_ORDER",
                            String.valueOf(po_id), "납품 예정일: " + old_expected + " -> " + new_expected) != 1) {
                        throw new SQLException("납품 일정 변경 로그 등록 실패");
                    }
                }

                sql = "update order_issues set issue_status = 'RESOLVED', "
                    + "resolved_by = ?, resolution = ?, resolved_at = sysdate "
                    + "where issue_id = ? and issue_status in ('OPEN', 'IN_PROGRESS')";
                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, user_id);
                pstmt.setString(2, resolution);
                pstmt.setLong(3, issue_id);
                if(pstmt.executeUpdate() != 1) {
                    throw new SQLException("업무 문제 해결 실패");
                }
                ndao.notifyIssue(conn, issue_id, "[발주 #" + po_id
                        + "] 업무 문제 해결: " + cut(title, 100), null, user_id);
                action = "RESOLVE";
            }

            if(pdao.insertActivityLog(conn, user_id, action, "ORDER_ISSUE",
                    String.valueOf(issue_id), "업무 문제 상태 변경: " + action) != 1) {
                throw new SQLException("활동 로그 등록 실패");
            }
            conn.commit();
            ended = true;
        } catch(SQLException | RuntimeException e) {
            rollback(conn, e);
            ended = true;
            throw e;
        } finally {
            close(rs);
            close(pstmt);
            finish(conn, oldAutoCommit, ended);
        }
    }//changeIssueTrans

    // 배송 상태를 PROBLEM으로 변경한 후 호출 (발주 행 잠금 및 Connection 공유)
    // 재배송 중 재발한 문제는 기존 문제를 유지하고 신고 내용은 활동 로그에 보존
    public long reportDeliveryProblem(Connection conn, long po_id, String user_id,
            String title, String description) throws SQLException {
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        long issue_id = 0;
        boolean repeated = false;
        String sql = "select issue_id from order_issues where po_id = ? "
                   + "and issue_type = 'DELIVERY_PROBLEM' "
                   + "and issue_status in ('OPEN', 'IN_PROGRESS') order by issue_id desc for update";
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            rs = pstmt.executeQuery();
            if(rs.next()) {
                issue_id = rs.getLong("issue_id");
                repeated = true;
            }
        } finally {
            close(rs);
            close(pstmt);
        }

        if(!repeated) {
            issue_id = insertIssue(conn, po_id, "DELIVERY_PROBLEM", title, user_id, description);
        }

        String message = "[발주 #" + po_id + "] "
                + (repeated ? "배송 문제 재발: " : "배송 문제 신고: ") + cut(title, 100);
        if(NotificationDAO.getInstance().notifyIssue(conn, issue_id, message, null, user_id) <= 0) {
            throw new SQLException("배송 문제 알림 등록 실패");
        }

        PurchaseOrderDAO pdao = PurchaseOrderDAO.getInstance();
        String action = repeated ? "ISSUE_REPEAT" : "ISSUE_CREATE";
        if(pdao.insertActivityLog(conn, user_id, action, "ORDER_ISSUE",
                String.valueOf(issue_id), "배송 문제: " + title) != 1) {
            throw new SQLException("활동 로그 등록 실패");
        }

        // 원래 신고 내용을 덮어쓰지 않고 재발 사유 전체를 로그에 저장
        if(repeated) {
            int start = 0;
            while(start < description.length()) {
                int end = Math.min(start + 300, description.length());
                if(end < description.length() && Character.isHighSurrogate(description.charAt(end - 1))) {
                    end--;
                }
                if(pdao.insertActivityLog(conn, user_id, action, "ORDER_ISSUE",
                        String.valueOf(issue_id), "재발 신고 내용: " + description.substring(start, end)) != 1) {
                    throw new SQLException("재발 신고 내용 저장 실패");
                }
                start = end;
            }
        }
        return issue_id;
    }//reportDeliveryProblem

    // [배송 연동] 재배송 진행·배송 취소 시 열린 배송 및 검수 문제의 알림 갱신
    // ShipmentDAO의 트랜잭션 conn을 그대로 사용 (commit/rollback은 호출자)
    public int notifyDeliveryProgress(Connection conn, long po_id, String user_id,
            String message) throws SQLException {
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        ArrayList<Long> issue_ids = new ArrayList<Long>();
        String sql = "select issue_id from order_issues where po_id = ? "
                   + "and issue_type in ('DELIVERY_PROBLEM', 'RECEIPT_MISMATCH') "
                   + "and issue_status in ('OPEN', 'IN_PROGRESS') for update";
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            rs = pstmt.executeQuery();
            while(rs.next()) {
                issue_ids.add(rs.getLong("issue_id"));
            }
        } finally {
            close(rs);
            close(pstmt);
        }
        for(long issue_id : issue_ids) {
            NotificationDAO.getInstance().notifyIssue(conn, issue_id,
                    "[발주 #" + po_id + "] " + message, null, user_id);
        }
        return issue_ids.size();
    }//notifyDeliveryProgress

    // ===================== 납품 지연 확인 =====================

    private static final String DELAY_COND =
              "po.order_status in ('APPROVED', 'PREPARING', 'SHIPPED') "
            + "and trunc(po.expected_at) < trunc(sysdate) "
            + "and not exists (select 1 from shipments s where s.po_id = po.po_id "
            + "and s.shipment_status = 'DELIVERED' and s.cancelled_at is null) "
            // 재배송 철회 후 발주 종료를 준비 중인 건은 지연 자동 재등록 제외
            + "and not exists (select 1 from shipments h join activity_logs w on w.target_type = 'SHIPMENT' and w.target_id = to_char(h.shipment_id) where h.po_id = po.po_id and h.shipment_status = 'CANCELLED' and h.shipment_id = (select max(h2.shipment_id) from shipments h2 where h2.po_id = h.po_id) and w.action = 'REDELIVERY_WITHDRAW' and not exists (select 1 from activity_logs a where a.target_type = 'SHIPMENT' and a.target_id = w.target_id and a.action = 'REDELIVERY' and a.log_id > w.log_id))";

    // 권한 있는 업무 문제 목록 진입 시 미도착 발주만 자동 감지
    public void detectDelayedIssues(String user_id) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        ArrayList<Long> po_ids = new ArrayList<Long>();
        String sql = "select po.po_id from purchase_orders po where " + DELAY_COND
                   + " and " + ACCESS_COND
                   + " and not exists (select 1 from order_issues oi where oi.po_id = po.po_id "
                   + "and oi.issue_type = 'DELIVERY_DELAY' and oi.issue_status in ('OPEN', 'IN_PROGRESS')) "
                   + "order by po.po_id";
        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);
            rs = pstmt.executeQuery();
            while(rs.next()) {
                po_ids.add(rs.getLong("po_id"));
            }
        } finally {
            close(rs);
            close(pstmt);
            close(conn);
        }
        // 발주별 트랜잭션으로 중복 등록 방지
        for(long po_id : po_ids) {
            detectDelayedIssue(po_id, user_id);
        }
    }//detectDelayedIssues

    private void detectDelayedIssue(long po_id, String user_id) throws SQLException {
        Connection conn = null;
        boolean oldAutoCommit = true;
        boolean ended = false;
        try {
            conn = DBConnection.getInstance().getConnection();
            oldAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            int permission = lockActor(conn, user_id);
            if(permission < 1 || permission > 3
                    || !PurchaseOrderDAO.getInstance().lockPurchaseOrder(conn, po_id)
                    || !canAccessOrder(conn, po_id, user_id)
                    || !isDelayed(conn, po_id)
                    || hasDuplicateIssue(conn, po_id, "DELIVERY_DELAY")) {
                conn.rollback();
                ended = true;
                return;
            }
            // 자동 감지이므로 reported_by는 NULL (기존 테이블 허용)
            long issue_id = insertIssue(conn, po_id, "DELIVERY_DELAY", "납품 지연", null,
                    "납품 예정일이 지났으나 유효 배송이 완료되지 않았습니다.");
            if(NotificationDAO.getInstance().insertIssueNotifications(conn, issue_id,
                    "[발주 #" + po_id + "] 납품 예정일이 지났습니다.") <= 0) {
                throw new SQLException("납품 지연 알림 등록 실패");
            }
            conn.commit();
            ended = true;
        } catch(SQLException | RuntimeException e) {
            rollback(conn, e);
            ended = true;
            throw e;
        } finally {
            finish(conn, oldAutoCommit, ended);
        }
    }//detectDelayedIssue

    // ===================== 내부 도우미 =====================

    private boolean isDelayed(Connection conn, long po_id) throws SQLException {
        return exists(conn, po_id, "select 1 from purchase_orders po where po.po_id = ? and " + DELAY_COND);
    }//isDelayed

    private int lockActor(Connection conn, String user_id) throws SQLException {
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int permission = 0;
        String sql = "select permission from users where user_id = ? and status = 'Y' for update";
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);
            rs = pstmt.executeQuery();
            if(rs.next()) {
                permission = rs.getInt("permission");
            }
        } finally {
            close(rs);
            close(pstmt);
        }
        return permission;
    }//lockActor

    private boolean canAccessOrder(Connection conn, long po_id, String user_id) throws SQLException {
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean flag = false;
        String sql = "select 1 from purchase_orders po where po.po_id = ? and " + ACCESS_COND;
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            pstmt.setString(2, user_id);
            rs = pstmt.executeQuery();
            flag = rs.next();
        } finally {
            close(rs);
            close(pstmt);
        }
        return flag;
    }//canAccessOrder

    // 업무 유형별 등록 가능 상태 및 중복 입고 확인
    private boolean canReport(Connection conn, long po_id, String type, int permission)
            throws SQLException {
        if("ORDER_PROBLEM".equals(type)) {
            return exists(conn, po_id, "select 1 from purchase_orders where po_id = ? "
                    + "and order_status in ('REQUESTED', 'APPROVED', 'PREPARING', 'SHIPPED')");
        }
        if("DELIVERY_DELAY".equals(type)) {
            return isDelayed(conn, po_id);
        }
        if(!exists(conn, po_id, "select 1 from purchase_orders po where po.po_id = ? "
                + "and po.order_status = 'SHIPPED' "
                + "and not exists (select 1 from stock_io io where io.po_id = po.po_id and io.io_type = 'IN')")) {
            return false;
        }
        if("DELIVERY_PROBLEM".equals(type)) {
            return exists(conn, po_id, "select 1 from shipments where po_id = ? "
                    + "and cancelled_at is null and shipment_status in ('SHIPPING', 'DELIVERED')");
        }
        if("RECEIPT_MISMATCH".equals(type) && permission == 3) {
            return exists(conn, po_id, "select 1 from shipments where po_id = ? "
                    + "and cancelled_at is null and shipment_status = 'DELIVERED'");
        }
        return false;
    }//canReport

    // 진행 중인 최신 유효 배송(SHIPPING/DELIVERED)을 PROBLEM으로
    private int markShipmentProblem(Connection conn, long po_id) throws SQLException {
        PreparedStatement pstmt = null;
        int cnt = 0;
        String sql = "update shipments s set shipment_status = 'PROBLEM' "
                   + "where s.po_id = ? and s.cancelled_at is null "
                   + "and s.shipment_status in ('SHIPPING', 'DELIVERED') "
                   + "and s.shipment_id = (select max(h.shipment_id) from shipments h where h.po_id = s.po_id) "
                   + "and exists (select 1 from purchase_orders po where po.po_id = s.po_id "
                   + "and po.order_status = 'SHIPPED') "
                   + "and not exists (select 1 from stock_io io where io.po_id = s.po_id and io.io_type = 'IN')";
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            cnt = pstmt.executeUpdate();
        } finally {
            close(pstmt);
        }
        return cnt;
    }//markShipmentProblem

    // 배송 문제 해결: 문제 이후 새 배송 도착 또는 재배송 결정 없는 취소
    private boolean canResolveDelivery(Connection conn, long po_id, Timestamp detected_at)
            throws SQLException {
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean flag = false;
        String sql = "select 1 from shipments s where s.po_id = ? "
                   + "and s.shipment_id = (select max(h.shipment_id) from shipments h where h.po_id = s.po_id) "
                   + "and s.shipment_status = 'DELIVERED' and s.cancelled_at is null "
                   + "and s.delivered_at >= ? "
                   + "and exists (select 1 from shipments h where h.po_id = s.po_id "
                   + "and h.shipment_id < s.shipment_id and h.shipment_status = 'CANCELLED')";
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            pstmt.setTimestamp(2, detected_at);
            rs = pstmt.executeQuery();
            flag = rs.next();
        } finally {
            close(rs);
            close(pstmt);
        }
        return flag || canCloseCancelled(conn, po_id);
    }//canResolveDelivery

    // 검수 불일치: 도착 또는 취소 조치 확인 후 재검수 가능
    private boolean canResolveReceipt(Connection conn, long po_id) throws SQLException {
        return exists(conn, po_id, "select 1 from shipments s where s.po_id = ? "
                + "and s.shipment_status = 'DELIVERED' and s.cancelled_at is null "
                + "and s.shipment_id = (select max(h.shipment_id) from shipments h where h.po_id = s.po_id)")
                || canCloseCancelled(conn, po_id);
    }//canResolveReceipt

    // 유효 배송과 미실행 재배송 결정이 없는 경우 종료 조치 확인
    private boolean canCloseCancelled(Connection conn, long po_id) throws SQLException {
        return exists(conn, po_id, "select 1 from shipments s where s.po_id = ? "
                + "and s.shipment_id = (select max(h.shipment_id) from shipments h where h.po_id = s.po_id) "
                + "and s.shipment_status = 'CANCELLED' "
                + "and not exists (select 1 from shipments h where h.po_id = s.po_id "
                + "and h.shipment_status <> 'CANCELLED') "
                + "and not exists (select 1 from activity_logs a where a.action = 'REDELIVERY' "
                + "and a.target_type = 'SHIPMENT' and a.target_id = to_char(s.shipment_id) "
                + "and not exists (select 1 from activity_logs w where w.target_type = 'SHIPMENT' and w.target_id = a.target_id and w.action = 'REDELIVERY_WITHDRAW' and w.log_id > a.log_id) )");
    }//canCloseCancelled

    private boolean exists(Connection conn, long po_id, String sql) throws SQLException {
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean flag = false;
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            rs = pstmt.executeQuery();
            flag = rs.next();
        } finally {
            close(rs);
            close(pstmt);
        }
        return flag;
    }//exists

    private boolean validText(String s, int max) {
        return s != null && !s.isBlank()
                && s.trim().getBytes(java.nio.charset.StandardCharsets.UTF_8).length <= max;
    }//validText

    private String cut(String s, int max) {
        if(s == null) {
            return "";
        }
        if(s.length() > max) {
            return s.substring(0, max) + "…";
        }
        return s;
    }//cut

    // DB 자원 종료
    private void close(AutoCloseable obj) {
        try {
            if(obj != null) {
                obj.close();
            }
        } catch(Exception e) {
            e.printStackTrace();
        }
    }//close

    private void rollback(Connection conn, Throwable e) throws SQLException {
        if(conn != null) {
            try {
                conn.rollback();
            } catch(SQLException ex) {
                e.addSuppressed(ex);
                throw ex;
            }
        }
    }//rollback

    private void finish(Connection conn, boolean oldAutoCommit, boolean ended) {
        if(conn != null) {
            try {
                if(ended) {
                    conn.setAutoCommit(oldAutoCommit);
                }
            } catch(SQLException e) {
                e.printStackTrace();
            } finally {
                close(conn);
            }
        }
    }//finish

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
