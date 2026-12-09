package inventory.dao;

import java.sql.*;

import common.DBConnection;
import inventory.bean.ReceiptBean;

public class StockIODAO {

    private static StockIODAO stockDao;

    private StockIODAO() {
    }

    public static StockIODAO getInstance() {
        if(stockDao == null) {
        	stockDao = new StockIODAO();
        }
        return stockDao;
    }
    
    
	// 입고 조회 결과를 ReceiptBean으로 
	public ReceiptBean makeReceiptBean(ResultSet rs) throws SQLException {
		ReceiptBean rb = new ReceiptBean();

		// 발주 정보
		rb.setPo_id(rs.getLong("po_id"));
		rb.setStorage_id(rs.getLong("storage_id"));
		rb.setProduct_id(rs.getLong("product_id"));
		rb.setOrder_quantity(rs.getLong("order_quantity"));
		rb.setOrder_status(rs.getString("order_status"));

		// 배송 정보 
		rb.setShipment_status(rs.getString("shipment_status"));
		rb.setTracking_number(rs.getString("tracking_number"));
		rb.setDelivered_at(rs.getTimestamp("delivered_at"));
		rb.setShipment_id(rs.getLong("shipment_id"));

		// 화면 출력용 정보 
		rb.setStorage_name(rs.getString("storage_name"));
		rb.setProduct_name(rs.getString("product_name"));
		
		return rb;
	}
	
    
    // 입고 대상 목록 조회
    
	// 담당 창고 입고 상세 조회
	public ReceiptBean getReceiptDetailByStorage(long po_id, long storage_id) {

		Connection conn = null;
		ReceiptBean rb = null;

		try {

			conn = DBConnection.getInstance().getConnection();

			// 트랜잭션용 메서드 재사용
			rb = getReceiptDetailByStorage(conn, po_id, storage_id);

		} catch (Exception e) {
			e.printStackTrace();

		} finally {
			try {
				if (conn != null) {
					conn.close();
				}
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}

		return rb;

	}// getReceiptDetailByStorage
    
	
	
    // 입고 상세 조회
    public ReceiptBean getReceiptDetail(long po_id){
    	Connection conn = null;
    	PreparedStatement pstmt = null;
    	ResultSet rs = null;
    	
    	ReceiptBean rb = null;
    	// join 3개 해서 where 로 
    	String sql = "SELECT po.po_id, po.storage_id, po.product_id, "
    	           + "po.order_quantity, po.order_status, "
    	           + "sh.shipment_id, sh.shipment_status, "
    	           + "sh.tracking_number, sh.delivered_at, "
    	           + "p.product_name, st.storage_name "
    	           + "FROM purchase_orders po "
    	           + "JOIN shipments sh ON po.po_id = sh.po_id "
    	           + "JOIN products p ON po.product_id = p.product_id "
    	           + "JOIN storage st ON po.storage_id = st.storage_id "
    	           + "WHERE po.po_id = ? "
    	           + "AND po.order_status = 'SHIPPED' "
    	           + "AND sh.shipment_status = 'DELIVERED' "
    	           + "AND sh.cancelled_at IS NULL "
    	           + "AND NOT EXISTS ( "
    	           + "    SELECT 1 FROM stock_io io "
    	           + "    WHERE io.po_id = po.po_id "
    	           + "    AND io.io_type = 'IN' "
    	           + ")";
    	
    	try {
    		conn = DBConnection.getInstance().getConnection();
    		
    		pstmt = conn.prepareStatement(sql);
    		pstmt.setLong(1, po_id);
    		
    		rs = pstmt.executeQuery();
    		
    		if(rs.next()) {
    			rb = new ReceiptBean();
    			
    			rb = makeReceiptBean(rs);
    		}
    		
    	}catch(Exception e) {
    		e.printStackTrace();
    	}finally {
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
			}catch(SQLException e) {
				e.printStackTrace();
			}
		}
    	
    	return rb;
    	
    } // getReceiptDetail
    
	// 담당 창고 입고 상세 조회 (트랜잭션용)
	public ReceiptBean getReceiptDetailByStorage(Connection conn, long po_id, long storage_id) throws SQLException {

		PreparedStatement pstmt = null;
		ResultSet rs = null;

		ReceiptBean rb = null;

		String sql = "SELECT po.po_id, po.storage_id, " + "po.product_id, po.order_quantity, po.order_status, "
				+ "sh.shipment_id, sh.shipment_status, " + "sh.tracking_number, sh.delivered_at, "
				+ "p.product_name, st.storage_name " + "FROM purchase_orders po "
				+ "JOIN shipments sh ON po.po_id = sh.po_id " + "JOIN products p ON po.product_id = p.product_id "
				+ "JOIN storage st ON po.storage_id = st.storage_id " + "WHERE po.po_id = ? " + "AND po.storage_id = ? "
				+ "AND po.order_status = 'SHIPPED' " + "AND sh.shipment_status = 'DELIVERED' "
				+ "AND sh.cancelled_at IS NULL " + "AND NOT EXISTS (" + "SELECT 1 FROM stock_io io "
				+ "WHERE io.po_id = po.po_id " + "AND io.io_type = 'IN')";

		try {

			pstmt = conn.prepareStatement(sql);

			pstmt.setLong(1, po_id);
			pstmt.setLong(2, storage_id);

			rs = pstmt.executeQuery();

			if (rs.next()) {
				rb = makeReceiptBean(rs);
			}

		} finally {
			if(rs != null) {
				rs.close();
			}
			if(pstmt != null) {
				pstmt.close();
			}
		}

		return rb;

	}// getReceiptDetailByStorage
	
    // 입고 검수
    
    // 중복 입고 검사
    
	// 입고 확정 전 발주 행 잠금
	public boolean lockPurchaseOrder(Connection conn, long po_id, long storage_id) throws SQLException {

		PreparedStatement pstmt = null;
		ResultSet rs = null;

		boolean flag = false;

		String sql = "select po_id from purchase_orders " 
		+ "where po_id = ? " + "and storage_id = ? " + "for update";

		try {

			pstmt = conn.prepareStatement(sql);

			pstmt.setLong(1, po_id);
			pstmt.setLong(2, storage_id);

			rs = pstmt.executeQuery();

			if (rs.next()) {
				flag = true;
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

	}// lockPurchaseOrder
    
    // 입고 확정
	
	// 입고 기록 등록
	public int insertReceipt(Connection conn, ReceiptBean rb , String user_id) throws SQLException{
		
		PreparedStatement pstmt = null;
		
		String sql = "insert into stock_io ("
	               + "io_id, storage_id, product_id, "
	               + "po_id, user_id, io_type, "
	               + "quantity, reason, created_at) "
	               + "values (stock_io_seq.nextval, ?, ?, "
	               + "?, ?, 'IN', ?, '발주 수량 검수 완료', sysdate) ";
		
		int cnt = -1;
		try {
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setLong(1, rb.getStorage_id());
	        pstmt.setLong(2, rb.getProduct_id());
	        pstmt.setLong(3, rb.getPo_id());
	        pstmt.setString(4, user_id);
	        pstmt.setLong(5, rb.getOrder_quantity());
	        
			
			cnt = pstmt.executeUpdate();
			
		}finally {
			if(pstmt != null) {
				pstmt.close();
			}
		}
		
		return cnt;
	}
    
    // 출고 등록 및 확정

    // 입출고 이력 조회

    // 기간별 입출고 이력 검색

    // 입출고 통계 조회

}