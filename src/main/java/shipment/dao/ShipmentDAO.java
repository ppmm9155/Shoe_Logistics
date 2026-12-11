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

	// 배송 등록 넌 지금 트랜직션을 해야 해 ㅇㅇ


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

	public ArrayList<ShipmentBean> selectAll() {

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		ArrayList<ShipmentBean> lists = new ArrayList<ShipmentBean>();

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "select * from shipments";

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
	// 발송 처리

	public int shipmentShipping(String shipment_id) {
		int cnt = -1;
		Connection conn = null;
		PreparedStatement pstmt = null;

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "update shipments set shipped_at = sysdate , shipment_status = 'SHIPPING'  where shipment_id = ?";

			pstmt = conn.prepareStatement(sql);

			pstmt.setString(1, shipment_id);

			cnt = pstmt.executeUpdate();

		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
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
	}

	// 수동 배송 상태 변경

	public int shipmentDeliver(String shipment_id) {

		int cnt = -1;
		Connection conn = null;
		PreparedStatement pstmt = null;

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "update shipments set delivered_at = sysdate , shipment_status = 'DELIVERED'  where shipment_id = ?";

			pstmt = conn.prepareStatement(sql);

			pstmt.setString(1, shipment_id);

			cnt = pstmt.executeUpdate();

		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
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
	}

	// 배송 취소

	public int cancelShipment(String shipment_id) {

		int cnt = -1;
		Connection conn = null;
		PreparedStatement pstmt = null;

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "update shipments set shipment_status = 'CANCELLED' , cancelled_at = sysdate where "
					+ "shipment_id = ? "
					+ "and shipment_status in ('READY', 'SHIPPING', 'PROBLEM')";

			pstmt = conn.prepareStatement(sql);

			pstmt.setString(1, shipment_id);

			cnt = pstmt.executeUpdate();


		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(pstmt != null)
					pstmt.close();
				if(conn != null)
					conn.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}

		return cnt;
	}

	// 재배송 등록

	public ArrayList<ShipmentBean> resendShow() {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		ArrayList<ShipmentBean> lists = new ArrayList<ShipmentBean>();

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "select * from shipments where shipment_status = 'CANCELLED' ";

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

	public int shipmentProblem(String shipment_id) { // deliver -> problem
		int cnt = -1;

		Connection conn = null;
		PreparedStatement pstmt = null;

		try {
			conn = DBConnection.getInstance().getConnection();
			
			String sql = "update shipments set shipment_status = 'PROBLEM'  where shipment_id = ?";
			
			
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setString(1, shipment_id);
			
			cnt = pstmt.executeUpdate();
			
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(pstmt!=null)
					pstmt.close();
				if(conn!=null)
					conn.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}

		return cnt;
	}

	public int resendShipment(ShipmentBean bean) {//재배송
		int cnt = -1;
		Connection conn = null;
		PreparedStatement pstmt = null;

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "update shipments set "
					+ "carrier_id = ?, tracking_number = ?, registered_by = ?, "
					+ "shipment_status = 'READY', "
					+ "shipped_at = null, delivered_at = null, "
					+ "last_checked_at = null, api_status = null "
					+ "where shipment_id = ? and shipment_status = 'PROBLEM'";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, bean.getCarrier_id());
			pstmt.setString(2, bean.getTracking_number());
			pstmt.setString(3, bean.getRegistered_by());
			pstmt.setLong(4, bean.getShipment_id());

			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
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
	}

	//재배송(트랜직션 기능)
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

	// 재배송 이력 조회

	//트랜직션을 사용한 배송 보내기 및 상태 변경
	public void registerShipment(ShipmentBean bean) throws SQLException {
		try (Connection conn = DBConnection.getInstance().getConnection()) {

			conn.setAutoCommit(false);
			try {


				int cnt1 = insertShipment(conn,bean);

				if(cnt1 != 1)
					throw new SQLException("배송 등록 실패");

				PurchaseOrderDAO purchasedao = PurchaseOrderDAO.getInstance();

				int cnt2 = purchasedao.updateShipment(conn, bean.getPo_id());
				if(cnt2 != 1)
					throw new SQLException("발주 변경 실패");

				conn.commit();

			} catch (SQLException | RuntimeException e) {
				conn.rollback();
				throw e;
			}


		}
	}

	public void resendShipmentTrans(ShipmentBean bean) throws SQLException {
		try (Connection conn = DBConnection.getInstance().getConnection()) {

			conn.setAutoCommit(false);
			try {
				int cnt1 = resendShipment(conn,bean);

				if(cnt1 != 1)
					throw new SQLException();

				PurchaseOrderDAO purchasedao = PurchaseOrderDAO.getInstance();

				int cnt2 = purchasedao.updateShipment(conn, bean.getPo_id());
				if(cnt2 != 1)
					throw new SQLException("발주 변경 실패");

				conn.commit();
			} catch (SQLException | RuntimeException e) {
				conn.rollback();
				throw e;
			}
		} 
	}





}