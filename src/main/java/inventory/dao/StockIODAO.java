package inventory.dao;

import java.sql.*;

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

		// 화면 출력용 정보 
		rb.setStorage_name(rs.getString("storage_name"));
		
		return rb;
	}
	
    
    // 입고 대상 목록 조회
    
    // 담당 창고 입고 상세 조회
    
    // 입고 상세 조회
    public ReceiptBean getReceiptDetail(long po_id){
    	Connection conn = null;
    	PreparedStatement pstmt = null;
    	ResultSet rs = null;
    	
    	ReceiptBean rb = null;
    	
    	String sql = "";
    	
    	try {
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
	
    // 입고 검수

    // 중복 입고 검사

    // 입고 확정

    // 출고 등록 및 확정

    // 입출고 이력 조회

    // 기간별 입출고 이력 검색

    // 입출고 통계 조회

}