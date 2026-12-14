package shipment.dao;

import java.sql.*;
import java.util.ArrayList;

import common.DBConnection;
import purchase.dao.PurchaseOrderDAO;
import shipment.bean.ShipmentBean;
import shipment.bean.ShipmentDetailBean;

public class ShipmentDAO {

	private static final ShipmentDAO instance = new ShipmentDAO();

	private ShipmentDAO() {
	}

	public static ShipmentDAO getInstance() {
		return instance;
	}

	// 배송 등록 (트랜잭션용)
	public int insertShipment(Connection conn, ShipmentBean bean) throws SQLException {
		String sql = "insert into shipments (shipment_id, po_id, carrier_id, tracking_number, registered_by) "
				+ "values (shipments_seq.nextval, ?, ?, ?, ?)";

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setLong(1, bean.getPo_id());
			pstmt.setString(2, bean.getCarrier_id());
			pstmt.setString(3, bean.getTracking_number());
			pstmt.setString(4, bean.getRegistered_by());
			return pstmt.executeUpdate();
		}
	}

	// 배송 목록 조회
	public ArrayList<ShipmentBean> selectAll(String userId) {
        return selectShipmentHistory(0, userId);
    }//selectAll

    // 배송 중인 목록 조회
    public ArrayList<ShipmentBean> selectShippingList(String userId) {
        return selectShipmentHistory(0, userId, true);
    }//selectShippingList

    // 배송 목록 및 재배송 이력 조회 (권한별 범위 제한)
    public ArrayList<ShipmentBean> selectShipmentHistory(long po_id, String userId) {
        return selectShipmentHistory(po_id, userId, false);
    }//selectShipmentHistory

    private ArrayList<ShipmentBean> selectShipmentHistory(
            long po_id, String userId, boolean shippingOnly) {

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		ArrayList<ShipmentBean> lists = new ArrayList<ShipmentBean>();

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "select s.* from shipments s "
					+ "join purchase_orders po on s.po_id = po.po_id "
					+ "where exists (select 1 from users u "
					+ "where u.user_id = ? and u.status = 'Y' and ("
					+ "u.permission = 1 "
					+ "or (u.permission = 2 and exists (select 1 from supply_manager sm "
					+ "where sm.user_id = u.user_id and sm.supply_id = po.supply_id)) "
					+ "or (u.permission = 3 and exists (select 1 from storage_manager stm "
					+ "where stm.user_id = u.user_id and stm.storage_id = po.storage_id)))) "
					+ (po_id > 0 ? "and s.po_id = ? " : "")
                    + (shippingOnly ? "and s.shipment_status = 'SHIPPING' " : "")
                    + "order by s.shipment_id";

			pstmt = conn.prepareStatement(sql);

			pstmt.setString(1, userId);
            if(po_id > 0) pstmt.setLong(2, po_id);

			rs = pstmt.executeQuery();

			while(rs.next()) {

				ShipmentBean shipbean = new ShipmentBean();

				shipbean.setShipment_id(rs.getLong("shipment_id"));
				shipbean.setPo_id(rs.getLong("po_id"));
				shipbean.setCarrier_id(rs.getString("carrier_id"));
				shipbean.setTracking_number(rs.getString("tracking_number"));
				shipbean.setShipment_status(rs.getString("shipment_status"));
				shipbean.setRegistered_by(rs.getString("registered_by"));
				shipbean.setCreated_at(rs.getTimestamp("created_at"));
				shipbean.setShipped_at(rs.getTimestamp("shipped_at"));
				shipbean.setDelivered_at(rs.getTimestamp("delivered_at"));
				shipbean.setLast_checked_at(rs.getTimestamp("last_checked_at"));
				shipbean.setApi_status(rs.getString("api_status"));
				shipbean.setCancelled_at(rs.getTimestamp("cancelled_at"));

				lists.add(shipbean);
			}

		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs!=null)
					rs.close();
				if(pstmt!=null)
					pstmt.close();
				if(conn!=null)
					conn.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}

		return lists;
	}

    // 배송 목록 전체 건수
    public int getShipmentCount(
            long po_id, String userId, boolean shippingOnly) {

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		int count = -1;

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "select count(*) as cnt from shipments s "
					+ "join purchase_orders po on s.po_id = po.po_id "
					+ "where exists (select 1 from users u "
					+ "where u.user_id = ? and u.status = 'Y' and ("
					+ "u.permission = 1 "
					+ "or (u.permission = 2 and exists (select 1 from supply_manager sm "
					+ "where sm.user_id = u.user_id and sm.supply_id = po.supply_id)) "
					+ "or (u.permission = 3 and exists (select 1 from storage_manager stm "
					+ "where stm.user_id = u.user_id and stm.storage_id = po.storage_id)))) "
					+ (po_id > 0 ? "and s.po_id = ? " : "")
                    + (shippingOnly ? "and s.shipment_status = 'SHIPPING' " : "");

			pstmt = conn.prepareStatement(sql);

			pstmt.setString(1, userId);
            if(po_id > 0) pstmt.setLong(2, po_id);

			rs = pstmt.executeQuery();

			if(rs.next()){
                count = rs.getInt("cnt");
            }

		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs!=null)
					rs.close();
				if(pstmt!=null)
					pstmt.close();
				if(conn!=null)
					conn.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}

		return count;
	}

    // 배송 목록 페이지 조회
    public ArrayList<ShipmentBean> selectShipmentHistory(
            long po_id, String userId, boolean shippingOnly, int startRow, int endRow) {

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		ArrayList<ShipmentBean> lists = new ArrayList<ShipmentBean>();

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "select s.* from shipments s "
					+ "join purchase_orders po on s.po_id = po.po_id "
					+ "where exists (select 1 from users u "
					+ "where u.user_id = ? and u.status = 'Y' and ("
					+ "u.permission = 1 "
					+ "or (u.permission = 2 and exists (select 1 from supply_manager sm "
					+ "where sm.user_id = u.user_id and sm.supply_id = po.supply_id)) "
					+ "or (u.permission = 3 and exists (select 1 from storage_manager stm "
					+ "where stm.user_id = u.user_id and stm.storage_id = po.storage_id)))) "
					+ (po_id > 0 ? "and s.po_id = ? " : "")
                    + (shippingOnly ? "and s.shipment_status = 'SHIPPING' " : "")
                    + "order by s.shipment_id";

			pstmt = conn.prepareStatement("select * from (select rownum as rank, t.* from ("
                + sql + ") t) where rank between ? and ? order by rank");

			pstmt.setString(1, userId);
            if(po_id > 0) pstmt.setLong(2, po_id);

			int idx = po_id > 0 ? 3 : 2;
            pstmt.setInt(idx++, startRow);
            pstmt.setInt(idx, endRow);
            rs = pstmt.executeQuery();

			while(rs.next()) {

				ShipmentBean shipbean = new ShipmentBean();

				shipbean.setShipment_id(rs.getLong("shipment_id"));
				shipbean.setPo_id(rs.getLong("po_id"));
				shipbean.setCarrier_id(rs.getString("carrier_id"));
				shipbean.setTracking_number(rs.getString("tracking_number"));
				shipbean.setShipment_status(rs.getString("shipment_status"));
				shipbean.setRegistered_by(rs.getString("registered_by"));
				shipbean.setCreated_at(rs.getTimestamp("created_at"));
				shipbean.setShipped_at(rs.getTimestamp("shipped_at"));
				shipbean.setDelivered_at(rs.getTimestamp("delivered_at"));
				shipbean.setLast_checked_at(rs.getTimestamp("last_checked_at"));
				shipbean.setApi_status(rs.getString("api_status"));
				shipbean.setCancelled_at(rs.getTimestamp("cancelled_at"));

				lists.add(shipbean);
			}

		} catch (SQLException e) {
            e.printStackTrace();
            return null;
		} finally {
			try {
				if(rs!=null)
					rs.close();
				if(pstmt!=null)
					pstmt.close();
				if(conn!=null)
					conn.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}

		return lists;
	}

	// 배송 상세 조회
	public ArrayList<ShipmentDetailBean> selectDetail(String shipment_id, String user_id) {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		ArrayList<ShipmentDetailBean> lists = new ArrayList<ShipmentDetailBean>();

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "select s.shipment_id, s.carrier_id, s.tracking_number, s.shipment_status, "
					+ "s.registered_by, s.created_at, s.shipped_at, s.delivered_at, "
					+ "s.last_checked_at, s.api_status, s.cancelled_at, "
					+ "po.po_id, po.order_quantity, po.order_status, "
					+ "po.request_user_id, po.requested_at, "
					+ "ud.name as request_user_name, "
					+ "p.product_name, p.brand, p.model_code, p.shoe_size, p.color, p.sku_code, "
					+ "sp.supply_id, sp.supply_name, st.storage_id, st.storage_name "
					+ "from shipments s "
					+ "join purchase_orders po on s.po_id = po.po_id "
					+ "join products p   on po.product_id = p.product_id "
					+ "join suppliers sp on po.supply_id = sp.supply_id "
					+ "join storage st   on po.storage_id = st.storage_id "
					+ "left join users_detail ud on po.request_user_id = ud.user_id "
					+ "where s.shipment_id = ? "
                    + "and exists (select 1 from users u "
                    + "where u.user_id = ? and u.status = 'Y' and ("
                    + "u.permission = 1 "
                    + "or (u.permission = 2 and exists (select 1 from supply_manager sm "
                    + "where sm.user_id = u.user_id and sm.supply_id = po.supply_id)) "
                    + "or (u.permission = 3 and exists (select 1 from storage_manager stm "
                    + "where stm.user_id = u.user_id and stm.storage_id = po.storage_id))))";

			pstmt = conn.prepareStatement(sql);

			pstmt.setString(1, shipment_id);
			pstmt.setString(2, user_id);

			rs = pstmt.executeQuery();

			if(rs.next()) {

				ShipmentDetailBean bean = new ShipmentDetailBean();

				// 배송
				bean.setShipment_id(rs.getLong("shipment_id"));
				bean.setCarrier_id(rs.getString("carrier_id"));
				bean.setTracking_number(rs.getString("tracking_number"));
				bean.setShipment_status(rs.getString("shipment_status"));
				bean.setRegistered_by(rs.getString("registered_by"));
				bean.setCreated_at(rs.getTimestamp("created_at"));
				bean.setShipped_at(rs.getTimestamp("shipped_at"));
				bean.setDelivered_at(rs.getTimestamp("delivered_at"));
				bean.setLast_checked_at(rs.getTimestamp("last_checked_at"));
				bean.setApi_status(rs.getString("api_status"));
				bean.setCancelled_at(rs.getTimestamp("cancelled_at"));

				// 발주
				bean.setPo_id(rs.getLong("po_id"));
				bean.setOrder_quantity(rs.getInt("order_quantity"));
				bean.setOrder_status(rs.getString("order_status"));
				bean.setRequest_user_id(rs.getString("request_user_id"));
				bean.setRequested_at(rs.getTimestamp("requested_at"));
				bean.setRequest_user_name(rs.getString("request_user_name"));

				// 상품
				bean.setProduct_name(rs.getString("product_name"));
				bean.setBrand(rs.getString("brand"));
				bean.setModel_code(rs.getString("model_code"));
				bean.setShoe_size(rs.getDouble("shoe_size"));
				bean.setColor(rs.getString("color"));
				bean.setSku_code(rs.getString("sku_code"));

				// 업체 / 창고
				bean.setSupply_id(rs.getLong("supply_id"));
				bean.setSupply_name(rs.getString("supply_name"));
				bean.setStorage_id(rs.getLong("storage_id"));
				bean.setStorage_name(rs.getString("storage_name"));

				lists.add(bean);
			}

		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(rs!=null)
					rs.close();
				if(pstmt!=null)
					pstmt.close();
				if(conn!=null)
					conn.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return lists;
	}

	// 배송번호로 발주번호 조회 (트랜잭션용)
    private long getPoId(Connection conn, String shipment_id) throws SQLException {
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        long po_id = 0;
        String sql = "select po_id from shipments where shipment_id = ?";
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, Long.parseLong(shipment_id));
            rs = pstmt.executeQuery();
            if(rs.next()) {
                po_id = rs.getLong(1);
            }
        } finally {
            if(rs != null) rs.close();
            if(pstmt != null) pstmt.close();
        }
        return po_id;
    }//getPoId

    // 발송 처리 (READY -> SHIPPING)
    private int shipmentShipping(Connection conn, String shipment_id) throws SQLException {
        String sql = "update shipments set shipped_at = sysdate, shipment_status = 'SHIPPING' "
                   + "where shipment_id = ? and shipment_status = 'READY'";
        return updateShipmentStatus(conn, shipment_id, sql);
    }//shipmentShipping

    // 수동 배송 완료 (SHIPPING -> DELIVERED)
    private int shipmentDeliver(Connection conn, String shipment_id) throws SQLException {
        String sql = "update shipments set delivered_at = sysdate, shipment_status = 'DELIVERED' "
                   + "where shipment_id = ? and shipment_status = 'SHIPPING'";
        return updateShipmentStatus(conn, shipment_id, sql);
    }//shipmentDeliver

    // 배송 취소 (READY / SHIPPING / PROBLEM -> CANCELLED)
    // 배송 완료 건은 검수 문제에 따른 관리자 재배송 결정 시에만 취소
    private int cancelShipment(Connection conn, String shipment_id) throws SQLException {
        String sql = "update shipments set shipment_status = 'CANCELLED', cancelled_at = sysdate "
                   + "where shipment_id = ? and shipment_status <> 'CANCELLED'";
        return updateShipmentStatus(conn, shipment_id, sql);
    }//cancelShipment

    // 배송 문제 (SHIPPING / DELIVERED -> PROBLEM)
    private int shipmentProblem(Connection conn, String shipment_id) throws SQLException {
        String sql = "update shipments set shipment_status = 'PROBLEM' "
                   + "where shipment_id = ? and shipment_status in ('SHIPPING', 'DELIVERED')";
        return updateShipmentStatus(conn, shipment_id, sql);
    }//shipmentProblem

    private int updateShipmentStatus(Connection conn, String shipment_id, String sql)
            throws SQLException {
        PreparedStatement pstmt = null;
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, Long.parseLong(shipment_id));
            return pstmt.executeUpdate();
        } finally {
            if(pstmt != null) pstmt.close();
        }
    }//updateShipmentStatus

    // 재배송 대상: 기존 배송에 운송장 정보를 덮어쓰지 않음
    // 배송 완료 후 발생한 업무 문제 확인
    private boolean hasDeliveryIssue(Connection conn, long po_id, String shipment_id)
            throws SQLException {
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean flag = false;
        String sql = "select count(*) from order_issues oi "
                   + "join shipments s on s.po_id = oi.po_id "
                   + "where oi.po_id = ? and s.shipment_id = ? "
                   + "and oi.issue_type in ('RECEIPT_MISMATCH', 'DELIVERY_PROBLEM') "
                   + "and oi.issue_status in ('OPEN', 'IN_PROGRESS') "
                   + "and oi.detected_at >= nvl(s.delivered_at, s.created_at)";
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            pstmt.setLong(2, Long.parseLong(shipment_id));
            rs = pstmt.executeQuery();
            if(rs.next()) {
                flag = rs.getLong(1) > 0;
            }
        } finally {
            if(rs != null) rs.close();
            if(pstmt != null) pstmt.close();
        }
        return flag;
    }//hasDeliveryIssue

    // 취소된 배송에 대한 관리자 재배송 결정 여부
    private boolean hasRedeliveryDecision(Connection conn, String shipment_id) throws SQLException {
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean flag = false;
        String sql = "select a.action from activity_logs a where a.target_type = 'SHIPMENT' "
                   + "and a.target_id = ? and a.action in ('REDELIVERY', 'REDELIVERY_WITHDRAW') "
                   + "order by a.log_id desc";
        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, String.valueOf(Long.parseLong(shipment_id)));
            rs = pstmt.executeQuery();
            if(rs.next()) {
                flag = "REDELIVERY".equals(rs.getString("action"));
            }
        } finally {
            if(rs != null) rs.close();
            if(pstmt != null) pstmt.close();
        }
        return flag;
    }//hasRedeliveryDecision

	// 배송 등록 가능 여부 검사 (발주 행 잠금 이후 호출)
	private boolean canRegisterShipment(Connection conn,
			long po_id, long supply_id) throws SQLException {

	    String sql = "select po.po_id "
	        + "from purchase_orders po "
	        + "where po.po_id = ? "
	        + "and po.supply_id = ? "
	        + "and po.order_status = 'PREPARING' "
	        + "and not exists ( "
	        + "    select 1 from shipments s "
	        + "    where s.po_id = po.po_id "
	        + "    and s.shipment_status <> 'CANCELLED' "
            + ") "
        + "and (not exists (select 1 from shipments h where h.po_id = po.po_id) "
        + "or exists (select 1 from shipments h join activity_logs a "
        + "on a.target_type = 'SHIPMENT' and a.target_id = to_char(h.shipment_id) "
        + "and a.action = 'REDELIVERY' where h.po_id = po.po_id "
        + "and not exists (select 1 from activity_logs w where w.target_type = 'SHIPMENT' and w.target_id = a.target_id and w.action = 'REDELIVERY_WITHDRAW' and w.log_id > a.log_id) "
        + "and h.shipment_id = (select max(h2.shipment_id) from shipments h2 where h2.po_id = po.po_id) "
        + "and h.shipment_status = 'CANCELLED')) "
        + "and not exists (select 1 from stock_io io where io.po_id = po.po_id and io.io_type = 'IN')";

	    try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

	        pstmt.setLong(1, po_id);
	        pstmt.setLong(2, supply_id);

	        try (ResultSet rs = pstmt.executeQuery()) {
	            return rs.next();
	        }
	    }
	}

	// 재배송 결정 버튼 표시 조건 (실제 변경은 트랜잭션에서 재검사)
    public boolean canDecideRedelivery(long po_id, long shipment_id, String user_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean flag = false;
        String sql = "select s.shipment_status, po.order_status "
                   + "from shipments s join purchase_orders po on po.po_id = s.po_id "
                   + "where po.po_id = ? and s.shipment_id = ? "
                   + "and exists (select 1 from users u where u.user_id = ? "
                   + "and u.permission = 1 and u.status = 'Y') "
                   + "and s.shipment_id = (select max(h.shipment_id) from shipments h where h.po_id = po.po_id) "
                   + "and not exists (select 1 from shipments h where h.po_id = po.po_id "
                   + "and h.shipment_id <> s.shipment_id and h.shipment_status <> 'CANCELLED') "
                   + "and not exists (select 1 from stock_io io where io.po_id = po.po_id and io.io_type = 'IN')";
        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            pstmt.setLong(2, shipment_id);
            pstmt.setString(3, user_id);
            rs = pstmt.executeQuery();
            if(rs.next()) {
                String st = rs.getString("shipment_status");
                String order_status = rs.getString("order_status");
                rs.close();
                rs = null;
                pstmt.close();
                pstmt = null;
                String id = String.valueOf(shipment_id);
                if("CANCELLED".equals(st)) {
                    flag = ("SHIPPED".equals(order_status) || "PREPARING".equals(order_status))
                           && !hasRedeliveryDecision(conn, id);
                } else if("SHIPPED".equals(order_status)) {
                    flag = "PROBLEM".equals(st)
                           || ("DELIVERED".equals(st) && hasDeliveryIssue(conn, po_id, id));
                }
            }
        } catch(SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if(rs != null) rs.close();
                if(pstmt != null) pstmt.close();
                if(conn != null) conn.close();
            } catch(SQLException e) {
                e.printStackTrace();
            }
        }
        return flag;
    }//canDecideRedelivery

    // 관리자 재배송 결정 철회 버튼 (새 배송 등록 전, 최신 취소 배송만)
    public boolean canWithdrawRedelivery(long po_id, long shipment_id, String user_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean flag = false;
        String sql = "select 1 from shipments s join purchase_orders po on po.po_id = s.po_id "
                   + "where s.po_id = ? and s.shipment_id = ? "
                   + "and po.order_status = 'PREPARING' and s.shipment_status = 'CANCELLED' "
                   + "and s.shipment_id = (select max(h.shipment_id) from shipments h where h.po_id = po.po_id) "
                   + "and not exists (select 1 from shipments h where h.po_id = po.po_id and h.shipment_status <> 'CANCELLED') "
                   + "and not exists (select 1 from stock_io io where io.po_id = po.po_id and io.io_type = 'IN') "
                   + "and exists (select 1 from users u where u.user_id = ? and u.status = 'Y' and u.permission = 1)";
        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, po_id);
            pstmt.setLong(2, shipment_id);
            pstmt.setString(3, user_id);
            rs = pstmt.executeQuery();
            if(rs.next()) {
                flag = hasRedeliveryDecision(conn, String.valueOf(shipment_id));
            }
        } catch(SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if(rs != null) {
                    rs.close();
                }
                if(pstmt != null) {
                    pstmt.close();
                }
                if(conn != null) {
                    conn.close();
                }
            } catch(SQLException e) {
                e.printStackTrace();
            }
        }
        return flag;
    }//canWithdrawRedelivery

	// ===================== 트랜잭션 =====================
	
	// 배송 등록 트랜잭션
	public void registerShipment(ShipmentBean bean, String user_id)
	        throws SQLException {

	    // 1. 필수 요청 정보 검사
	    if (bean == null || bean.getPo_id() <= 0
	            || user_id == null || user_id.isBlank()) {
	        throw new SQLException("잘못된 배송 등록 요청입니다.");
	    }

	    // 2. 택배사 및 운송장 유효성 검사
	    String carrier_id = bean.getCarrier_id();
	    String tracking_number = bean.getTracking_number();

	    if (carrier_id == null || carrier_id.isBlank()
	            || tracking_number == null
	            || tracking_number.isBlank()) {
	        throw new SQLException("택배사와 운송장을 입력하세요.");
	    }

	    carrier_id = carrier_id.trim();
	    tracking_number = tracking_number.trim();

	    if (carrier_id.length() > 100
	            || tracking_number.length() > 100
	            || !tracking_number.matches("[0-9]+")) {
	        throw new SQLException("배송 정보 형식이 올바르지 않습니다.");
	    }

	    bean.setCarrier_id(carrier_id);
	    bean.setTracking_number(tracking_number);

	    // 등록자는 로그인 사용자로 지정
	    bean.setRegistered_by(user_id);

	    PurchaseOrderDAO orderdao = PurchaseOrderDAO.getInstance();

	    try (Connection conn =
	            DBConnection.getInstance().getConnection()) {

	        boolean oldAutoCommit = conn.getAutoCommit();
	        boolean transactionEnded = false;

	        conn.setAutoCommit(false);

	        try {

	            // 3. 로그인 사용자의 소속 공급업체 조회
	            long supply_id =
	                    orderdao.getManagerSupplyId(conn, user_id);

	            // 4. 현재 계정 상태, 권한, 소속 검사
	            if (supply_id <= 0
	                    || !orderdao.isValidActor(
	                            conn, user_id, 2, supply_id)) {

	                throw new SQLException("배송 등록 권한이 없습니다.");
	            }

	            // 5. 발주 행 잠금
	            if (!orderdao.lockPurchaseOrder(
	                    conn, bean.getPo_id())) {

	                throw new SQLException("존재하지 않는 발주입니다.");
	            }

	            // 6. 발주 상태, 소속 및 중복 배송 검사
	            if (!canRegisterShipment(
	                    conn, bean.getPo_id(), supply_id)) {

	                throw new SQLException(
	                        "배송 등록이 불가능한 발주입니다.");
	            }

	            // 7. 배송 정보 등록 (READY)
	            int cnt = insertShipment(conn, bean);

	            if (cnt != 1) {
	                throw new SQLException("배송 등록 실패");
	            }

	            // 기존 업무 문제의 재배송 등록 알림 갱신 (일반 배송은 알림 없음)
            OrderIssueDAO.getInstance().notifyDeliveryProgress(conn, bean.getPo_id(),
                    user_id, "관련 배송이 등록되었습니다. 실제 도착 후 조치 내용을 확인하세요.");

            // 8. 배송 등록 확정
	            conn.commit();
	            transactionEnded = true;

	        } catch (SQLException | RuntimeException e) {

	            try {
	                conn.rollback();
	                transactionEnded = true;
	            } catch (SQLException rollbackError) {
	                e.addSuppressed(rollbackError);
	            }

	            throw e;

	        } finally {

	            if (transactionEnded) {
	                conn.setAutoCommit(oldAutoCommit);
	            }
	        }
	    }
	}

    // 배송 시작 + 발주 PREPARING -> SHIPPED
    // 재배송 + 발주 SHIPPED -> PREPARING
    // 배송 취소는 발주 종료와 분리
    public void changeShipmentStatus(String shipment_id, String user_id,
            String check, String reason) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean oldAutoCommit = true;
        boolean transactionEnded = false;
        int cnt = 0;
        long po_id = 0;
        String action = null;
        String description = null;

        if(user_id == null || user_id.isBlank()
                || shipment_id == null || !shipment_id.matches("[0-9]+")) {
            throw new SQLException("잘못된 배송 요청입니다.");
        }
        try {
            if(Long.parseLong(shipment_id) <= 0) throw new NumberFormatException();
        } catch(NumberFormatException e) {
            throw new SQLException("잘못된 배송 번호입니다.", e);
        }

        if(!"3".equals(check) && !"4".equals(check) && !"5".equals(check)
                && !"6".equals(check) && !"7".equals(check) && !"8".equals(check)) {
            throw new SQLException("지원하지 않는 배송 요청입니다.");
        }
        if("3".equals(check) || "6".equals(check) || "7".equals(check) || "8".equals(check)) {
            if(reason == null || reason.isBlank() || reason.trim().length() > 200) {
                throw new SQLException("사유를 200자 이내로 입력하세요.");
            }
            reason = reason.trim();
        }

        PurchaseOrderDAO orderdao = PurchaseOrderDAO.getInstance();

        try {
            conn = DBConnection.getInstance().getConnection();
            oldAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);

            // 현재 계정 및 권한 검사
            // 수동 완료·문제 변경 권한은 협의 전까지 관리자만 허용
            long supply_id = 0;
            if("4".equals(check)) {
                supply_id = orderdao.getManagerSupplyId(conn, user_id);
                if(!orderdao.isValidActor(conn, user_id, 2, supply_id)) {
                    throw new SQLException("발송 권한이 없습니다.");
                }
            } else if(!orderdao.isValidActor(conn, user_id, 1, null)) {
                throw new SQLException("관리자 권한이 필요합니다.");
            }

            // 폼에서 넘어온 po_id 대신 DB에서 조회
            po_id = getPoId(conn, shipment_id);
            if(po_id <= 0 || !orderdao.lockPurchaseOrder(conn, po_id)) {
                throw new SQLException("배송 정보 없음");
            }

            // 발주 행 잠금 이후 현재 상태, 소속, 최신 배송 및 입고 이력 확인
            String sql = "select s.shipment_status, po.order_status, po.supply_id "
                       + "from shipments s join purchase_orders po on s.po_id = po.po_id "
                       + "where s.shipment_id = ? and po.po_id = ? "
                       + "and s.shipment_id = (select max(h.shipment_id) from shipments h where h.po_id = po.po_id) "
                       + "and not exists (select 1 from shipments h where h.po_id = po.po_id "
                       + "and h.shipment_id <> s.shipment_id and h.shipment_status <> 'CANCELLED') "
                       + "and not exists (select 1 from stock_io io where io.po_id = po.po_id and io.io_type = 'IN')";
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, Long.parseLong(shipment_id));
            pstmt.setLong(2, po_id);
            rs = pstmt.executeQuery();

            if(!rs.next()) {
                throw new SQLException("현재 배송을 변경할 수 없습니다.");
            }
            String shipment_status = rs.getString("shipment_status");
            String order_status = rs.getString("order_status");
            long order_supply_id = rs.getLong("supply_id");
            rs.close();
            rs = null;
            pstmt.close();
            pstmt = null;

            if("4".equals(check)) {
                if(supply_id != order_supply_id || !"PREPARING".equals(order_status)
                        || !"READY".equals(shipment_status)) {
                    throw new SQLException("발송 가능한 소속 배송이 아닙니다.");
                }
                cnt = shipmentShipping(conn, shipment_id);
                if(cnt != 1 || orderdao.shipOrder(conn, po_id) != 1) {
                    throw new SQLException("발송 처리 실패");
                }
                action = "SHIP";
                description = "배송 발송";
            } else if("5".equals(check)) {
                if(!"SHIPPED".equals(order_status) || !"SHIPPING".equals(shipment_status)) {
                    throw new SQLException("배송 완료 가능한 상태가 아닙니다.");
                }
                cnt = shipmentDeliver(conn, shipment_id);
                action = "DELIVER";
                description = "배송 완료";
            } else if("6".equals(check)) {
                if(!"SHIPPED".equals(order_status)
                        || (!"SHIPPING".equals(shipment_status) && !"DELIVERED".equals(shipment_status))) {
                    throw new SQLException("배송 문제 처리 가능한 상태가 아닙니다.");
                }
                cnt = shipmentProblem(conn, shipment_id);
                // 기존 업무 문제 및 알림 메서드 사용 (같은 트랜잭션)
                OrderIssueDAO issuedao = OrderIssueDAO.getInstance();
                if(cnt != 1) {
                    throw new SQLException("배송 문제 상태 변경 실패");
                }
                issuedao.reportDeliveryProblem(conn, po_id, user_id, "배송 문제", reason);
                action = "DELIVERY_PROBLEM";
                description = "배송 문제: " + reason;
            } else if("3".equals(check)) {
                if(!("PREPARING".equals(order_status) && "READY".equals(shipment_status))
                        && !("SHIPPED".equals(order_status)
                        && ("SHIPPING".equals(shipment_status) || "PROBLEM".equals(shipment_status)))) {
                    throw new SQLException("배송 취소 가능한 상태가 아닙니다.");
                }
                cnt = cancelShipment(conn, shipment_id);
                action = "CANCEL_SHIPMENT";
                description = "배송 취소: " + reason;
            } else if("8".equals(check)) {
                // 관리자 재배송 철회: 기존 배송·결정 이력 보존, 신규 등록 권한만 철회
                if(!"PREPARING".equals(order_status) || !"CANCELLED".equals(shipment_status)
                        || !hasRedeliveryDecision(conn, shipment_id)) {
                    throw new SQLException("철회 가능한 재배송 결정이 없습니다.");
                }
                cnt = 1;
                action = "REDELIVERY_WITHDRAW";
                description = "재배송 결정 철회: " + reason;
            } else {
                // 관리자 재배송 결정: 기존 배송 이력을 보존하고 신규 배송 등록 허용
                boolean cancelled = "CANCELLED".equals(shipment_status);
                boolean shipped = "SHIPPED".equals(order_status);
                boolean preparing = "PREPARING".equals(order_status);
                boolean deliveredIssue = "DELIVERED".equals(shipment_status)
                        && hasDeliveryIssue(conn, po_id, shipment_id);
                if(!(shipped && ("PROBLEM".equals(shipment_status) || deliveredIssue || cancelled))
                        && !(preparing && cancelled)) {
                    throw new SQLException("재배송 결정 가능한 상태가 아닙니다.");
                }
                if(cancelled && hasRedeliveryDecision(conn, shipment_id)) {
                    throw new SQLException("이미 재배송이 결정된 배송입니다.");
                }
                if(!cancelled && cancelShipment(conn, shipment_id) != 1) {
                    throw new SQLException("기존 배송 취소 실패");
                }
                if(shipped && orderdao.restorePreparingForRedelivery(conn, po_id) != 1) {
                    throw new SQLException("발주 상태 변경 실패");
                }
                cnt = 1;
                action = "REDELIVERY";
                description = "재배송 결정(기존 물품 처리 확인): " + reason;
            }

            if(cnt != 1 || orderdao.insertActivityLog(conn, user_id, action,
                    "SHIPMENT", String.valueOf(Long.parseLong(shipment_id)), description) != 1) {
                throw new SQLException("배송 변경 또는 활동 로그 저장 실패");
            }

            // 업무 문제가 있는 경우에만 배송 처리 결과를 알림에 반영
            if("3".equals(check) || "4".equals(check) || "5".equals(check) || "7".equals(check) || "8".equals(check)) {
                OrderIssueDAO.getInstance().notifyDeliveryProgress(conn, po_id, user_id,
                        description + " (업무 문제 해결 여부는 관리자가 확인)");
            }

            conn.commit();
            transactionEnded = true;
        } catch(SQLException | RuntimeException e) {
            if(conn != null) {
                try {
                    conn.rollback();
                    transactionEnded = true;
                } catch(SQLException ex) {
                    e.addSuppressed(ex);
                }
            }
            throw e;
        } finally {
            try {
                if(rs != null) rs.close();
            } finally {
                try {
                    if(pstmt != null) pstmt.close();
                } finally {
                    if(conn != null) {
                        try {
                            if(transactionEnded) conn.setAutoCommit(oldAutoCommit);
                        } finally {
                            conn.close();
                        }
                    }
                }
            }
        }
    }//changeShipmentStatus
}
