package inventory.dao;

import java.sql.*;

import common.DBConnection;
import inventory.bean.ReceiptBean;
import inventory.bean.StockIOBean;
import purchase.dao.PurchaseOrderDAO;
import shipment.dao.OrderIssueDAO;
import shipment.dao.NotificationDAO;
import java.util.ArrayList;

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
	public ArrayList<ReceiptBean> getReceipt(long storage_id){
		
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		
		String sql = "select po.po_id, po.storage_id, po.product_id, "
	               + "po.order_quantity, po.order_status, "
	               + "sh.shipment_id, sh.shipment_status, "
	               + "sh.tracking_number, sh.delivered_at, "
	               + "p.product_name, st.storage_name "
	               + "from purchase_orders po "
	               + "join shipments sh on po.po_id = sh.po_id "
	               + "join products p on po.product_id = p.product_id "
	               + "join storage st on po.storage_id = st.storage_id "
	               + "where po.order_status = 'SHIPPED' "
	               + "and sh.shipment_status = 'DELIVERED' "
	               + "and sh.cancelled_at is null "
	               + "and not exists ("
	               + "select 1 from stock_io io "
	               + "where io.po_id = po.po_id "
	               + "and io.io_type = 'IN') ";
		
		ArrayList<ReceiptBean> lists = new ArrayList<ReceiptBean>();
		
		// 담당 창고 조회인 경우에만
		if(storage_id > 0){

	        sql += "and po.storage_id = ? ";

	    }
		
		sql += "order by sh.delivered_at desc, po.po_id desc ";
		
		try {
			conn = DBConnection.getInstance().getConnection();
			
			pstmt = conn.prepareStatement(sql);
			
			// 담당 창고 조회인 경우에만 
	        if(storage_id > 0){

	            pstmt.setLong(1, storage_id);

	        }
	        
	        rs = pstmt.executeQuery();
	        
	        while(rs.next()) {
	        	ReceiptBean rb = new ReceiptBean();
	        	
	        	rb = makeReceiptBean(rs);
	        	
	        	lists.add(rb);
	        	
	        }
			
		}catch(Exception e) {
			e.printStackTrace();
			//
			lists.clear();
		}finally {
			try {
				if(rs != null) {
					rs.close();
				}
				if(pstmt != null) {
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
	}//getReceipt
    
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

		}finally {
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
	
	// 입고 검수 및 불일치 사유 반환
	private String getReceiptMismatchReason(ReceiptBean rb,
	        long actual_product_id, long actual_storage_id,
	        long actual_quantity){

	    String reason = "";

	    // 상품 불일치
	    if(rb.getProduct_id() != actual_product_id){

	        reason += "상품 불일치 (발주 상품: "
	                + rb.getProduct_id()
	                + ", 실제 상품: " + actual_product_id + ") ";

	    }

	    // 창고 불일치
	    if(rb.getStorage_id() != actual_storage_id){

	        reason += "창고 불일치 (발주 창고: "
	                + rb.getStorage_id()
	                + ", 실제 창고: " + actual_storage_id + ") ";

	    }

	    // 수량 불일치
	    if(rb.getOrder_quantity() != actual_quantity){

	        reason += "수량 불일치 (발주 수량: "
	                + rb.getOrder_quantity()
	                + ", 실제 수량: " + actual_quantity + ") ";

	    }

	    return reason;

	}//getReceiptMismatchReason
    
    // 중복 입고 검사
    
	// 담당 창고 활성 상태 검사
	public boolean isActiveStorage(Connection conn, long storage_id)
	        throws SQLException {

	    PreparedStatement pstmt = null;
	    ResultSet rs = null;

	    boolean flag = false;

	    String sql = "select storage_id from storage "
	            + "where storage_id = ? "
	            + "and status = 'Y' for update";

	    try{

	        pstmt = conn.prepareStatement(sql);

	        pstmt.setLong(1, storage_id);

	        rs = pstmt.executeQuery();

	        if(rs.next()) {
	            flag = true;
	        }

	    }finally {
	        if(rs != null) {
	            rs.close();
	        }
	        if(pstmt != null) {
	            pstmt.close();
	        }

	    }

	    return flag;

	}//isActiveStorage
	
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
    
	// 입고 기록 등록
	public int insertReceipt(Connection conn, ReceiptBean rb, String user_id) throws SQLException {

		PreparedStatement pstmt = null;

		String sql = "insert into stock_io (" + "io_id, storage_id, product_id, " + "po_id, user_id, io_type, "
				+ "quantity, reason, created_at) " + "values (stock_io_seq.nextval, ?, ?, "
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

		} finally {
			if (pstmt != null) {
				pstmt.close();
			}
		}

		return cnt;
	} // insertReceipt
	
	// 입고 확정 (트랜잭션)
	public int confirmReceipt(long po_id, long storage_id, long actual_product_id, long actual_storage_id,
			long actual_quantity, String user_id) throws Exception {
		
		NotificationDAO notificationDao = NotificationDAO.getInstance();
		PurchaseOrderDAO purchaseDao = PurchaseOrderDAO.getInstance();
		InventoryDAO inventoryDao = InventoryDAO.getInstance();
		OrderIssueDAO issueDao = OrderIssueDAO.getInstance();

		ReceiptBean rb = null;

		// Connection 생성 //계정접속이후
		try (Connection conn = DBConnection.getInstance().getConnection()) {

			//일단 자동 커밋 해제
			conn.setAutoCommit(false);

			try {
				// 해당 isValidActor 를 가져와서 검사시키고 문제생기면 sql인셉션시키는거네 다른것들 전부다
				// 그래서 throw 로 SQLException 으로 던지는거고
				
				// 현재 사용자 권한 및 담당 창고 재검사
				if (!purchaseDao.isValidActor(conn, user_id, 3, storage_id)) {

				    throw new SQLException("입고 처리 권한이 없습니다");

				}

				// 담당 창고 활성 상태 검사
				if (!isActiveStorage(conn, storage_id)) {

				    throw new SQLException("운영 중인 창고가 아닙니다");

				}

				// 발주 행 잠금
				if (!lockPurchaseOrder(conn, po_id, storage_id)) {

				    throw new SQLException("발주 행 잠금 실패");

				}

				// 입고 대상 재조회 및 중복 입고 검사 (동시에처리할때도 고려)
				rb = getReceiptDetailByStorage(conn, po_id, storage_id);

				if (rb == null) {

					throw new SQLException("입고 가능한 발주가 아닙니다");

				}

				// 상품, 창고, 수량 재검수
				String reason = getReceiptMismatchReason(rb,
				        actual_product_id, actual_storage_id, actual_quantity);

				// 검수 불일치 시 입고 보류
				if(!reason.equals("")) {

				    // 동일한 미해결 업무 문제가 있는지 검사
				    if(issueDao.hasDuplicateIssue(conn, po_id, "RECEIPT_MISMATCH")) {

				        // 이미 등록된 업무 문제가 있으므로 중복 등록하지 않음
				        conn.rollback();

				        return -2;
				    }

				    // 업무 문제 등록 및 생성된 issue_id 반환
				    long issue_id = issueDao.insertIssue(
				            conn,
				            po_id,
				            "RECEIPT_MISMATCH",
				            "입고 검수 불일치",
				            user_id,
				            reason
				    );

				    // 업무 문제 관련 사용자 알림 등록
				    int cnt = notificationDao.insertIssueNotifications(
				            conn,
				            issue_id,
				            "발주 " + po_id + "번의 입고 검수가 불일치합니다."
				    );

				    // 알림이 등록되지 않으면 강제로 예외 발생
				    if(cnt <= 0) {
				        throw new SQLException("업무 문제 알림 등록 실패");
				    }

				    // 업무 문제와 알림 등록 확정
				    conn.commit();

				    // 입고 보류
				    return -2;

				}

				// 미해결 업무 문제 검사
				if (issueDao.hasUnresolvedIssue(conn, po_id)) {

					throw new SQLException("미해결 업무 문제가 있습니다");

				}

				// 입고 기록 등록
				if (insertReceipt(conn, rb, user_id) != 1) {

					throw new SQLException("입고 기록 등록 실패");

				}

				// 재고 수량 증가
				if (inventoryDao.increaseQuantity(conn, rb) != 1) {

					throw new SQLException("재고 수량 증가 실패");

				}

				// 발주 상태 변경
				// SQL 인셉션 발생안해도 처리건수가 1이아니면 강제로 예외 발생시킴
				if (purchaseDao.receiveOrder(conn, po_id) != 1) {
					
					throw new SQLException("발주 상태 변경 실패");

				}

				//  모든 SQL이 1건씩 정상 처리되면 변경 사항 확정
				conn.commit();
				

				return 1;

			} catch (Exception e) { // Exception e 
				// 하나라도 실패하면 전체 취소 롤백
				try {
					conn.rollback();

				} catch (Exception rollbackError) {
					// rollback 중 발생한 예외를 기존 예외에 추가하여 보존
					e.addSuppressed(rollbackError);
				}

				// 호출한 쪽으로 예외 전달
				throw e;

			}
		} // 전체 try

	}// confirmReceipt
	
    
    // 출고 등록 및 확정
    public int confirmOutbound(Connection conn, StockIOBean bean) throws SQLException {
        if (conn == null || bean == null || bean.getStorage_id() <= 0
                || bean.getProduct_id() <= 0 || bean.getQuantity() <= 0) {
            return 0;
        }
        PreparedStatement pstmtInven = null;
        PreparedStatement pstmtIo = null;

        // 보유 재고가 충분할 때만 조건부 차감 (동시 출고 시 음수 재고 차단)
        String sqlInven = "update inventory "
                        + "set quantity = quantity - ?, updated_at = sysdate "
                        + "where storage_id = ? and product_id = ? and quantity >= ?";

        // 확정된 출고 기록 추가 (출고이므로 po_id는 null)
        String sqlIo = "insert into stock_io ("
                     + "io_id, storage_id, product_id, po_id, user_id, "
                     + "io_type, quantity, destination, reason, created_at"
                     + ") values ("
                     + "stock_io_seq.nextval, ?, ?, null, ?, "
                     + "'OUT', ?, ?, ?, sysdate)";
        try {
            pstmtInven = conn.prepareStatement(sqlInven);
            pstmtInven.setLong(1, bean.getQuantity());
            pstmtInven.setLong(2, bean.getStorage_id());
            pstmtInven.setLong(3, bean.getProduct_id());
            pstmtInven.setLong(4, bean.getQuantity());

            int updated = pstmtInven.executeUpdate();
            if (updated != 1) {
                return -1;
            }

            pstmtIo = conn.prepareStatement(sqlIo);
            pstmtIo.setLong(1, bean.getStorage_id());
            pstmtIo.setLong(2, bean.getProduct_id());
            pstmtIo.setString(3, bean.getUser_id());
            pstmtIo.setLong(4, bean.getQuantity());
            pstmtIo.setString(5, bean.getDestination());
            pstmtIo.setString(6, bean.getReason());

            return pstmtIo.executeUpdate();
        } finally {
            if (pstmtInven != null) pstmtInven.close();
            if (pstmtIo != null) pstmtIo.close();
        }
    } // confirmOutbound

    // 입출고 이력 조회

    // 기간별 입출고 이력 검색

    // 입출고 통계 조회

}