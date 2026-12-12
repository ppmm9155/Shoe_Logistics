package shipment.dao;
import shipment.dao.OrderIssueDAO;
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
					+ "order by s.shipment_id";

			pstmt = conn.prepareStatement(sql);

			pstmt.setString(1, userId);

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

	// 배송 상세 조회
	public ArrayList<ShipmentDetailBean> selectDetail(String shipment_id) {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		ArrayList<ShipmentDetailBean> lists = new ArrayList<ShipmentDetailBean>();

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "select s.shipment_id, s.carrier_id, s.tracking_number, s.shipment_status, "
					+ "s.registered_by, s.created_at, s.shipped_at, s.delivered_at, "
					+ "po.po_id, po.order_quantity, po.order_status, "
					+ "po.request_user_id, po.requested_at, "
					+ "ud.name as request_user_name, "
					+ "p.product_name, p.brand, p.model_code, p.shoe_size, p.color, p.sku_code, "
					+ "sp.supply_name, st.storage_name "
					+ "from shipments s "
					+ "join purchase_orders po on s.po_id = po.po_id "
					+ "join products p   on po.product_id = p.product_id "
					+ "join suppliers sp on po.supply_id = sp.supply_id "
					+ "join storage st   on po.storage_id = st.storage_id "
					+ "left join users_detail ud on po.request_user_id = ud.user_id "
					+ "where s.shipment_id = ?";

			pstmt = conn.prepareStatement(sql);

			pstmt.setString(1, shipment_id);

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
				bean.setSupply_name(rs.getString("supply_name"));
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

	// 배송번호로 발주번호 조회 + 배송 행 잠금 (트랜잭션용)
	private long getPoId(Connection conn, String shipment_id) throws SQLException {
		String sql = "select po_id from shipments where shipment_id = ? for update";

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setString(1, shipment_id);
			try (ResultSet rs = pstmt.executeQuery()) {
				if (rs.next()) {
					return rs.getLong("po_id");
				}
			}
		}
		return 0;
	}

	// 발송 처리 (READY -> SHIPPING)
	public int shipmentShipping(Connection conn, String shipment_id) throws SQLException {
		String sql = "update shipments set shipped_at = sysdate, shipment_status = 'SHIPPING' "
				+ "where shipment_id = ? and shipment_status = 'READY'";

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setString(1, shipment_id);
			return pstmt.executeUpdate();
		}
	}

	// 수동 배송 완료 (SHIPPING -> DELIVERED)
	public int shipmentDeliver(Connection conn, String shipment_id) throws SQLException {
		String sql = "update shipments set delivered_at = sysdate, shipment_status = 'DELIVERED' "
				+ "where shipment_id = ? and shipment_status = 'SHIPPING'";

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setString(1, shipment_id);
			return pstmt.executeUpdate();
		}
	}

	// 배송 취소 (READY / SHIPPING / PROBLEM -> CANCELLED)
	public int cancelShipment(Connection conn, String shipment_id) throws SQLException {
		String sql = "update shipments set shipment_status = 'CANCELLED', cancelled_at = sysdate "
				+ "where shipment_id = ? "
				+ "and shipment_status in ('READY', 'SHIPPING', 'PROBLEM')";

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setString(1, shipment_id);
			return pstmt.executeUpdate();
		}
	}

	// 재배송 대상(PROBLEM) 목록
	public ArrayList<ShipmentBean> resendShow() {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		ArrayList<ShipmentBean> lists = new ArrayList<ShipmentBean>();

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "select * from shipments where shipment_status = 'PROBLEM'";

			pstmt = conn.prepareStatement(sql);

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
				if(rs != null)
					rs.close();
				if(pstmt != null)
					pstmt.close();
				if(conn != null)
					conn.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}

		return lists;
	}

	// 배송 문제 (SHIPPING / DELIVERED -> PROBLEM)
	public int shipmentProblem(Connection conn, String shipment_id) throws SQLException {
		String sql = "update shipments set shipment_status = 'PROBLEM' "
				+ "where shipment_id = ? and shipment_status in ('SHIPPING', 'DELIVERED')";

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setString(1, shipment_id);
			return pstmt.executeUpdate();
		}
	}

	// 재배송 (PROBLEM -> READY, 트랜잭션용)
	public int resendShipment(Connection conn, ShipmentBean bean) throws SQLException {
		String sql = "update shipments set "
				+ "carrier_id = ?, tracking_number = ?, registered_by = ?, "
				+ "shipment_status = 'READY', "
				+ "shipped_at = null, delivered_at = null, "
				+ "last_checked_at = null, api_status = null, cancelled_at = null "
				+ "where shipment_id = ? and shipment_status = 'PROBLEM'";

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setString(1, bean.getCarrier_id());
			pstmt.setString(2, bean.getTracking_number());
			pstmt.setString(3, bean.getRegistered_by());
			pstmt.setLong(4, bean.getShipment_id());
			return pstmt.executeUpdate();
		}
	}

	// 재배송 이력 조회 (TODO)

	// ===================== 트랜잭션 =====================

	// 배송 등록 + 발주 APPROVED -> PREPARING
	public void registerShipment(ShipmentBean bean) throws SQLException {
		try (Connection conn = DBConnection.getInstance().getConnection()) {

			conn.setAutoCommit(false);
			try {
				int cnt1 = insertShipment(conn, bean);
				if(cnt1 != 1)
					throw new SQLException("배송 등록 실패");

				int cnt2 = PurchaseOrderDAO.getInstance().updateShipment(conn, bean.getPo_id());
				if(cnt2 != 1)
					throw new SQLException("발주 변경 실패");

				conn.commit();

			} catch (SQLException | RuntimeException e) {
				conn.rollback();
				throw e;
			}
		}
	}

	// 배송 시작 + 발주 PREPARING -> SHIPPED
	public void shipmentShippingTrans(String shipment_id) throws SQLException {
		try (Connection conn = DBConnection.getInstance().getConnection()) {

			conn.setAutoCommit(false);
			try {
				long po_id = getPoId(conn, shipment_id);
				if(po_id <= 0)
					throw new SQLException("배송 정보 없음");

				int cnt1 = shipmentShipping(conn, shipment_id);
				if(cnt1 != 1)
					throw new SQLException("배송 시작 실패 (READY 상태 아님)");

				int cnt2 = PurchaseOrderDAO.getInstance().shipOrder(conn, po_id);
				if(cnt2 != 1)
					throw new SQLException("발주 변경 실패 (PREPARING 상태 아님)");

				conn.commit();

			} catch (SQLException | RuntimeException e) {
				conn.rollback();
				throw e;
			}
		}
	}

	// 재배송 + 발주 SHIPPED -> PREPARING
	public void resendShipmentTrans(ShipmentBean bean) throws SQLException {
		try (Connection conn = DBConnection.getInstance().getConnection()) {

			conn.setAutoCommit(false);
			try {
				// 폼에서 넘어온 po_id 대신 DB에서 조회
				long po_id = getPoId(conn, String.valueOf(bean.getShipment_id()));
				if(po_id <= 0)
					throw new SQLException("배송 정보 없음");

				int cnt1 = resendShipment(conn, bean);
				if(cnt1 != 1)
					throw new SQLException("재배송 등록 실패 (PROBLEM 상태 아님)");

				int cnt2 = PurchaseOrderDAO.getInstance().restorePreparingForRedelivery(conn, po_id);
				if(cnt2 != 1)
					throw new SQLException("발주 변경 실패 (SHIPPED 상태 아님)");
				
				OrderIssueDAO.getInstance().resolveDeliveryIssues(conn, po_id, bean.getRegistered_by(),
						"재배송 등록 (택배사: " + bean.getCarrier_id()
						+ ", 운송장: " + bean.getTracking_number() + ")");
				
				conn.commit();

			} catch (SQLException | RuntimeException e) {
				conn.rollback();
				throw e;
			}
		}
	}
	
	public void cancelShipmentTrans(String shipment_id , String loginId) throws SQLException {
		try (Connection conn = DBConnection.getInstance().getConnection()) {

			conn.setAutoCommit(false);
			try {
				long po_id = getPoId(conn, shipment_id);
				if(po_id <= 0)
					throw new SQLException("배송 정보 없음");

				int cnt1 = cancelShipment(conn, shipment_id);
				if(cnt1 != 1)
					throw new SQLException("배송 취소 실패 (취소 가능한 상태 아님)");

				int cnt2 = PurchaseOrderDAO.getInstance().cancelOrderByShipment(conn, po_id);
				if(cnt2 != 1)
					throw new SQLException("발주 취소 실패 (PREPARING/SHIPPED 상태 아님)");
				
				OrderIssueDAO.getInstance().resolveDeliveryIssues(conn, po_id, loginId,
						"배송 취소 (발주 취소)");
				conn.commit();

			} catch (SQLException | RuntimeException e) {
				conn.rollback();
				throw e;
			}
		}
	}
}