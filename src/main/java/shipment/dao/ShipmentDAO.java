package shipment.dao;

import java.sql.*;
import java.util.ArrayList;

import common.DBConnection;
import shipment.bean.ShipmentBean;

public class ShipmentDAO {

	private static final ShipmentDAO instance = new ShipmentDAO();

	private ShipmentDAO() {
	}

	public static ShipmentDAO getInstance() {
		return instance;
	}

	// 배송 등록

	public int insertShipment(ShipmentBean bean) {
		int cnt = -1;

		Connection conn = null;
		PreparedStatement pstmt = null;

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "insert into shipments (shipment_id, po_id, carrier_id, tracking_number , registered_by )";
			sql += "values (shipments_seq.nextval,?,?,?,?)";

			pstmt = conn.prepareStatement(sql);

			pstmt.setLong(1, bean.getPo_id());
			pstmt.setString(2, bean.getCarrier_id());
			pstmt.setString(3,bean.getTracking_number());
			pstmt.setString(4, bean.getRegistered_by());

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

	// 발송 처리

	// 수동 배송 상태 변경

	// 배송 취소

	// 재배송 등록

	public ArrayList<ShipmentBean> resendShow() {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		ArrayList<ShipmentBean> lists = new ArrayList<ShipmentBean>();

		try {
			conn = DBConnection.getInstance().getConnection();

			String sql = "select * from shipments where shipment_status = 'PROBLEM' ";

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

	public int resendShipment(ShipmentBean bean) {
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
				if (pstmt != null) pstmt.close();
				if (conn != null) conn.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}

	// 재배송 이력 조회

}