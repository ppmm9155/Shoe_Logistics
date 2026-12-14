package inventory.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;

import common.DBConnection;
import inventory.bean.ReceiptBean;
import inventory.bean.StockIOBean;
import purchase.dao.PurchaseOrderDAO;
import shipment.dao.NotificationDAO;
import shipment.dao.OrderIssueDAO;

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
	
	// 입출고 이력 조회용으로 
	public StockIOBean makeStockIOBean(ResultSet rs) throws SQLException {

	    StockIOBean sb = new StockIOBean();

	    sb.setIo_id(rs.getLong("io_id"));
	    sb.setStorage_id(rs.getLong("storage_id"));
	    sb.setProduct_id(rs.getLong("product_id"));

	    // 출고 기록은 발주 번호가 null 이므로 별도 처리
	    long po_id = rs.getLong("po_id");

	    // 발주 번호가 null 인지 확인
	    // null 인지 확인하는건 wasNull() null 인지 확인하는게 여러가지있는데
	    // 이게 제일 편함
	    if(rs.wasNull()){
	        sb.setPo_id(null);
	    }else{
	        sb.setPo_id(po_id);
	    }

	    sb.setUser_id(rs.getString("user_id"));
	    sb.setIo_type(rs.getString("io_type"));
	    sb.setQuantity(rs.getLong("quantity"));
	    sb.setDestination(rs.getString("destination"));
	    sb.setReason(rs.getString("reason"));
	    sb.setCreated_at(rs.getTimestamp("created_at"));

	    // JOIN을 통해 조회한 창고명 및 상품명
	    sb.setStorage_name(rs.getString("storage_name"));
	    sb.setProduct_name(rs.getString("product_name"));

	    return sb;

	}//makeStockIOBean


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

	// 입고 대상 전체 건수
	public int getReceiptCount(long storage_id){

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		String sql = "select count(*) as cnt from purchase_orders po "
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

		int count = -1;

		// 담당 창고 조회인 경우에만
		if(storage_id > 0){

			sql += "and po.storage_id = ? ";

		}

		

		try {
			conn = DBConnection.getInstance().getConnection();

			pstmt = conn.prepareStatement(sql);

			// 담당 창고 조회인 경우에만 
			if(storage_id > 0){

				pstmt.setLong(1, storage_id);

			}

			rs = pstmt.executeQuery();

			if(rs.next()){
                count = rs.getInt("cnt");
            }

		}catch(Exception e) {
			e.printStackTrace();
			return -1;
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


		return count;
	}//getReceiptCount

	// 입고 대상 페이지 조회
	public ArrayList<ReceiptBean> getReceipt(long storage_id, int startRow, int endRow){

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

		sql += "order by sh.delivered_at desc, po.po_id desc, sh.shipment_id desc ";

		try {
			conn = DBConnection.getInstance().getConnection();

			pstmt = conn.prepareStatement("select * from (select rownum as rank, t.* from ("
                + sql + ") t) where rank between ? and ? order by rank");

			// 담당 창고 조회인 경우에만 
			if(storage_id > 0){

				pstmt.setLong(1, storage_id);

			}

			int idx = storage_id > 0 ? 2 : 1;
            pstmt.setInt(idx++, startRow);
            pstmt.setInt(idx, endRow);
            rs = pstmt.executeQuery();

			while(rs.next()) {
				ReceiptBean rb = new ReceiptBean();

				rb = makeReceiptBean(rs);

				lists.add(rb);

			}

		}catch(Exception e) {
			e.printStackTrace();
			return null;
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
			long actual_quantity, String user_id, boolean confirmMismatch) throws Exception {

		NotificationDAO notificationDao = NotificationDAO.getInstance();
		PurchaseOrderDAO purchaseDao = PurchaseOrderDAO.getInstance();
		InventoryDAO inventoryDao = InventoryDAO.getInstance();
		OrderIssueDAO issueDao = OrderIssueDAO.getInstance();

		ReceiptBean rb = null;

		try (Connection conn = DBConnection.getInstance().getConnection()) {

			conn.setAutoCommit(false);

			try {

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

				// 입고 대상 재조회 및 중복 입고 검사
				rb = getReceiptDetailByStorage(conn, po_id, storage_id);

				if (rb == null) {

					throw new SQLException("입고 가능한 발주가 아닙니다");

				}

				// 상품, 창고, 수량 재검수
				String reason = getReceiptMismatchReason(rb,
						actual_product_id, actual_storage_id, actual_quantity);

				// 검수 불일치 시 입고 보류
				if (!reason.equals("")) {

				    // 실제 불일치를 확정하지 않은 경우
				    // 업무 문제를 등록하지 않고 재검수 기회 제공
				    if (!confirmMismatch) {
				        conn.rollback();
				        return -3;
				    }

				    // 이미 등록된 미해결 검수 불일치 문제 검사
				    if (issueDao.hasDuplicateIssue(
				            conn, po_id, "RECEIPT_MISMATCH")) {

				        conn.rollback();
				        return -2;
				    }

				    // 실제 검수 불일치 문제 등록
				    long issue_id = issueDao.insertIssue(
				            conn,
				            po_id,
				            "RECEIPT_MISMATCH",
				            "입고 검수 불일치",
				            user_id,
				            reason
				    );

				    // 관련 사용자에게 알림 등록
				    int cnt = notificationDao.insertIssueNotifications(
				            conn,
				            issue_id,
				            "발주 " + po_id + "번의 입고 검수가 불일치합니다."
				    );

				    if (cnt <= 0) {
				        throw new SQLException("업무 문제 알림 등록 실패");
				    }

				    conn.commit();

				    return -2;
				}

				// 문제 등록 요청이지만 재검수 결과가 일치하는 경우
				if (confirmMismatch) {
				    conn.rollback();
				    return -5;
				}

				// 미해결 업무 문제 검사
				if (issueDao.hasUnresolvedIssue(conn, po_id)) {
				    conn.rollback();
				    return -4;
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
				if (purchaseDao.receiveOrder(conn, po_id) != 1) {

					throw new SQLException("발주 상태 변경 실패");

				}

				// 입고 활동 로그 등록 (같은 트랜잭션)
                if(purchaseDao.insertActivityLog(conn, user_id, "RECEIVE", "PURCHASE_ORDER",
                        String.valueOf(po_id), "입고 확정: " + rb.getOrder_quantity()) != 1) {
                    throw new SQLException("입고 활동 로그 등록 실패");
                }

				conn.commit();

				return 1;

			} catch (Exception e) {
				try {
					conn.rollback();

				} catch (Exception rollbackError) {
					e.addSuppressed(rollbackError);
				}

				throw e;

			}
		}

	}// confirmReceipt
	
	// 입출고 이력 조회 및 검색
	public ArrayList<StockIOBean> getStockHistory(
	        long storage_id, String keyword, String io_type,
	        String startDate, String endDate) {

	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;

	    ArrayList<StockIOBean> lists = new ArrayList<StockIOBean>();

	    String sql = "select io.io_id, io.storage_id, io.product_id, "
	               + "io.po_id, io.user_id, io.io_type, "
	               + "io.quantity, io.destination, io.reason, "
	               + "io.created_at, st.storage_name, p.product_name "
	               + "from stock_io io "
	               + "join storage st on io.storage_id = st.storage_id "
	               + "join products p on io.product_id = p.product_id "
	               + "where 1=1 ";

	    // 잘못된 창고 번호 차단
	    if(storage_id < 0){
	        return lists;
	    }

	    // 창고별 검색
	    if(storage_id > 0){
	        sql += "and io.storage_id = ? ";
	    }

	    // 상품명 검색
	    if(keyword != null && !keyword.isBlank()){
	        sql += "and p.product_name like ? ";
	    }

	    // 입고 또는 출고 유형 검색
	    if("IN".equals(io_type) || "OUT".equals(io_type)){
	        sql += "and io.io_type = ? ";
	    }

	    // 시작일 검색
	    if(startDate != null && !startDate.isBlank()){
	        sql += "and io.created_at >= to_date(?, 'YYYY-MM-DD') ";
	    }

	    // 종료일 검색
	    if(endDate != null && !endDate.isBlank()){
	        sql += "and io.created_at < to_date(?, 'YYYY-MM-DD') + 1 ";
	    }

	    // 최근 입출고 기록부터 조회
	    sql += "order by io.created_at desc, io.io_id desc";

	    try{
	        conn = DBConnection.getInstance().getConnection();

	        pstmt = conn.prepareStatement(sql);
	        
	        // 조건에따라 idx 즉 번호가 변경됨
	        int idx = 1;
	        
	        // 창고 번호 
	        if(storage_id > 0){
	            pstmt.setLong(idx++, storage_id);
	        }

	        // 상품명 
	        if(keyword != null && !keyword.isBlank()){
	            pstmt.setString(idx++, "%" + keyword.trim() + "%");
	        }

	        // 입출고 유형 
	        if("IN".equals(io_type) || "OUT".equals(io_type)){
	            pstmt.setString(idx++, io_type);
	        }

	        // 시작일 
	        if(startDate != null && !startDate.isBlank()){
	            pstmt.setString(idx++, startDate);
	        }

	        // 종료일 
	        if(endDate != null && !endDate.isBlank()){
	            pstmt.setString(idx++, endDate);
	        }

	        rs = pstmt.executeQuery();

	        while(rs.next()){
	            StockIOBean sb = makeStockIOBean(rs);
	            lists.add(sb);

	        }

	    }catch(SQLException e){
	        e.printStackTrace();
	        lists.clear();
	    }finally{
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

	    return lists;

	}//getStockHistory


	// 입출고 이력 전체 건수
	public int getStockHistoryCount(
	        long storage_id, String keyword, String io_type,
	        String startDate, String endDate) {

	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;

	    int count = -1;

	    String sql = "select count(*) as cnt from stock_io io "
	               + "join storage st on io.storage_id = st.storage_id "
	               + "join products p on io.product_id = p.product_id "
	               + "where 1=1 ";

	    // 잘못된 창고 번호 차단
	    if(storage_id < 0){
	        return 0;
	    }

	    // 창고별 검색
	    if(storage_id > 0){
	        sql += "and io.storage_id = ? ";
	    }

	    // 상품명 검색
	    if(keyword != null && !keyword.isBlank()){
	        sql += "and p.product_name like ? ";
	    }

	    // 입고 또는 출고 유형 검색
	    if("IN".equals(io_type) || "OUT".equals(io_type)){
	        sql += "and io.io_type = ? ";
	    }

	    // 시작일 검색
	    if(startDate != null && !startDate.isBlank()){
	        sql += "and io.created_at >= to_date(?, 'YYYY-MM-DD') ";
	    }

	    // 종료일 검색
	    if(endDate != null && !endDate.isBlank()){
	        sql += "and io.created_at < to_date(?, 'YYYY-MM-DD') + 1 ";
	    }



	    try{
	        conn = DBConnection.getInstance().getConnection();

	        pstmt = conn.prepareStatement(sql);
	        
	        // 조건에따라 idx 즉 번호가 변경됨
	        int idx = 1;
	        
	        // 창고 번호 
	        if(storage_id > 0){
	            pstmt.setLong(idx++, storage_id);
	        }

	        // 상품명 
	        if(keyword != null && !keyword.isBlank()){
	            pstmt.setString(idx++, "%" + keyword.trim() + "%");
	        }

	        // 입출고 유형 
	        if("IN".equals(io_type) || "OUT".equals(io_type)){
	            pstmt.setString(idx++, io_type);
	        }

	        // 시작일 
	        if(startDate != null && !startDate.isBlank()){
	            pstmt.setString(idx++, startDate);
	        }

	        // 종료일 
	        if(endDate != null && !endDate.isBlank()){
	            pstmt.setString(idx++, endDate);
	        }

	        rs = pstmt.executeQuery();

	        if(rs.next()){
                count = rs.getInt("cnt");
            }

	    }catch(SQLException e){
	        e.printStackTrace();
	        return -1;
	    }finally{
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

	    return count;

	}//getStockHistoryCount


	// 입출고 이력 페이지 조회
	public ArrayList<StockIOBean> getStockHistory(
	        long storage_id, String keyword, String io_type,
	        String startDate, String endDate, int startRow, int endRow) {

	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;

	    ArrayList<StockIOBean> lists = new ArrayList<StockIOBean>();

	    String sql = "select io.io_id, io.storage_id, io.product_id, "
	               + "io.po_id, io.user_id, io.io_type, "
	               + "io.quantity, io.destination, io.reason, "
	               + "io.created_at, st.storage_name, p.product_name "
	               + "from stock_io io "
	               + "join storage st on io.storage_id = st.storage_id "
	               + "join products p on io.product_id = p.product_id "
	               + "where 1=1 ";

	    // 잘못된 창고 번호 차단
	    if(storage_id < 0){
	        return lists;
	    }

	    // 창고별 검색
	    if(storage_id > 0){
	        sql += "and io.storage_id = ? ";
	    }

	    // 상품명 검색
	    if(keyword != null && !keyword.isBlank()){
	        sql += "and p.product_name like ? ";
	    }

	    // 입고 또는 출고 유형 검색
	    if("IN".equals(io_type) || "OUT".equals(io_type)){
	        sql += "and io.io_type = ? ";
	    }

	    // 시작일 검색
	    if(startDate != null && !startDate.isBlank()){
	        sql += "and io.created_at >= to_date(?, 'YYYY-MM-DD') ";
	    }

	    // 종료일 검색
	    if(endDate != null && !endDate.isBlank()){
	        sql += "and io.created_at < to_date(?, 'YYYY-MM-DD') + 1 ";
	    }

	    // 최근 입출고 기록부터 조회
	    sql += "order by io.created_at desc, io.io_id desc";
        sql = "select * from (select rownum as rank, t.* from (" + sql
            + ") t) where rank between ? and ? order by rank";

	    try{
	        conn = DBConnection.getInstance().getConnection();

	        pstmt = conn.prepareStatement(sql);
	        
	        // 조건에따라 idx 즉 번호가 변경됨
	        int idx = 1;
	        
	        // 창고 번호 
	        if(storage_id > 0){
	            pstmt.setLong(idx++, storage_id);
	        }

	        // 상품명 
	        if(keyword != null && !keyword.isBlank()){
	            pstmt.setString(idx++, "%" + keyword.trim() + "%");
	        }

	        // 입출고 유형 
	        if("IN".equals(io_type) || "OUT".equals(io_type)){
	            pstmt.setString(idx++, io_type);
	        }

	        // 시작일 
	        if(startDate != null && !startDate.isBlank()){
	            pstmt.setString(idx++, startDate);
	        }

	        // 종료일 
	        if(endDate != null && !endDate.isBlank()){
	            pstmt.setString(idx++, endDate);
	        }

	        pstmt.setInt(idx++, startRow);
            pstmt.setInt(idx, endRow);
            rs = pstmt.executeQuery();

	        while(rs.next()){
	            StockIOBean sb = makeStockIOBean(rs);
	            lists.add(sb);

	        }

	    }catch(SQLException e){
	        e.printStackTrace();
	        return null;
	    }finally{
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

	    return lists;

	}//getStockHistory


	// 출고 등록 및 확정
	public int confirmOutbound(Connection conn, StockIOBean bean) throws SQLException {
		if (conn == null || bean == null || bean.getStorage_id() <= 0
				|| bean.getProduct_id() <= 0 || bean.getQuantity() <= 0) {
			return 0;
		}
		// 현재 사용자 권한 및 담당 창고 활성 상태 검사
        if(bean.getUser_id() == null || bean.getUser_id().isBlank()
                || !PurchaseOrderDAO.getInstance().isValidActor(
                        conn, bean.getUser_id(), 3, bean.getStorage_id())) {
            throw new SQLException("출고 처리 권한이 없습니다.");
        }

        if(!isActiveStorage(conn, bean.getStorage_id())) {
            throw new SQLException("운영 중인 창고가 아닙니다.");
        }

        PreparedStatement pstmtInven = null;
		PreparedStatement pstmtIo = null;

		String sqlInven = "update inventory "
				+ "set quantity = quantity - ?, updated_at = sysdate "
				+ "where storage_id = ? and product_id = ? and quantity >= ?";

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

			int cnt = pstmtIo.executeUpdate();
            if(cnt != 1) {
                throw new SQLException("출고 기록 등록 실패");
            }

            // 출고 활동 로그 등록 (같은 트랜잭션)
            if(PurchaseOrderDAO.getInstance().insertActivityLog(conn, bean.getUser_id(),
                    "STOCK_OUT", "PRODUCT", String.valueOf(bean.getProduct_id()),
                    "창고 " + bean.getStorage_id() + " 출고 수량: " + bean.getQuantity()) != 1) {
                throw new SQLException("출고 활동 로그 등록 실패");
            }

            return cnt;
		} finally {
			if (pstmtInven != null) pstmtInven.close();
			if (pstmtIo != null) pstmtIo.close();
		}
	} // confirmOutbound

	// 입출고 통계 조회(1. 상단 핵심 요약-> 기간 내 입출고 합계 + 현재 재고 요약)
	// storageId <= 0 이면 전체 창고(관리자), storageId > 0 이면 해당 창고(창고 관리자)
	public Map<String, Long> getStatSummary(long storageId, String startDate, String endDate) {
		Connection conn = null;
		PreparedStatement pstmtIo = null;
		PreparedStatement pstmtInv = null;
		ResultSet rsIo = null;
		ResultSet rsInv = null;

		Map<String, Long> summary = new HashMap<String, Long>();
		summary.put("in_count", 0L);
		summary.put("in_qty", 0L);
		summary.put("out_count", 0L);
		summary.put("out_qty", 0L);
		summary.put("total_stock", 0L);
		summary.put("low_stock_count", 0L);

		StringBuilder sqlIo = new StringBuilder();
		sqlIo.append("select io_type, count(*) as cnt, NVL(SUM(quantity), 0) as total_qty ");
		sqlIo.append("from stock_io ");
		sqlIo.append("where created_at >= TO_DATE(?, 'YYYY-MM-DD') ");
		sqlIo.append("  and created_at < TO_DATE(?, 'YYYY-MM-DD') + 1 ");
		if (storageId > 0) {
			sqlIo.append("  and storage_id = ? ");
		}
		sqlIo.append("group by io_type");

		StringBuilder sqlInv = new StringBuilder();
		sqlInv.append("select NVL(sum(quantity), 0) as total_stock, ");
		sqlInv.append("       NVL(sum(case when quantity < safety_stock then 1 else 0 end), 0) as low_cnt ");
		sqlInv.append("from inventory ");
		if (storageId > 0) {
			sqlInv.append("where storage_id = ? ");
		}

		try {
			conn = DBConnection.getInstance().getConnection();

			pstmtIo = conn.prepareStatement(sqlIo.toString());
			pstmtIo.setString(1, startDate);
			pstmtIo.setString(2, endDate);
			if (storageId > 0) {
				pstmtIo.setLong(3, storageId);
			}
			rsIo = pstmtIo.executeQuery();
			while (rsIo.next()) {
				String type = rsIo.getString("io_type");
				if ("IN".equals(type)) {
					summary.put("in_count", rsIo.getLong("cnt"));
					summary.put("in_qty", rsIo.getLong("total_qty"));
				} else if ("OUT".equals(type)) {
					summary.put("out_count", rsIo.getLong("cnt"));
					summary.put("out_qty", rsIo.getLong("total_qty"));
				}
			}

			pstmtInv = conn.prepareStatement(sqlInv.toString());
			if (storageId > 0) {
				pstmtInv.setLong(1, storageId);
			}
			rsInv = pstmtInv.executeQuery();
			if (rsInv.next()) {
				summary.put("total_stock", rsInv.getLong("total_stock"));
				summary.put("low_stock_count", rsInv.getLong("low_cnt"));
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			try {
				if (rsInv != null) rsInv.close();
				if (pstmtInv != null) pstmtInv.close();
				if (rsIo != null) rsIo.close();
				if (pstmtIo != null) pstmtIo.close();
				if (conn != null) conn.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return summary;
	} // getStatSummary

	// 입출고 통계 조회 (2. 상품별 기간 내 입출고 합계 + 현재 재고·안전 재고)
	public ArrayList getProductIoStats(long storageId, String startDate, String endDate) {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		ArrayList list = new ArrayList();

		StringBuilder sql = new StringBuilder();
		sql.append("select p.product_id, p.sku_code, p.brand, p.product_name, p.shoe_size, p.color, ");
		sql.append("       NVL(io.in_cnt, 0) as in_cnt, NVL(io.in_qty, 0) as in_qty, ");
		sql.append("       NVL(io.out_cnt, 0) as out_cnt, NVL(io.out_qty, 0) as out_qty, ");
		sql.append("       NVL(inv.cur_qty, 0) as cur_qty, NVL(inv.safety_qty, 0) as safety_qty ");
		sql.append("from products p ");
		sql.append("left join ( ");
		sql.append("    select product_id, ");
		sql.append("           sum(case when io_type = 'IN' then 1 else 0 end) as in_cnt, ");
		sql.append("           sum(case when io_type = 'IN' then quantity else 0 end) as in_qty, ");
		sql.append("           sum(case when io_type = 'OUT' then 1 else 0 end) as out_cnt, ");
		sql.append("           sum(case when io_type = 'OUT' then quantity else 0 end) as out_qty ");
		sql.append("    from stock_io ");
		sql.append("    where created_at >= TO_DATE(?, 'YYYY-MM-DD') ");
		sql.append("      and created_at < TO_DATE(?, 'YYYY-MM-DD') + 1 ");
		if (storageId > 0) {
			sql.append("      and storage_id = ? ");
		}
		sql.append("    group by product_id ");
		sql.append(") io on p.product_id = io.product_id ");
		sql.append("left join ( ");
		sql.append("    select product_id, sum(quantity) as cur_qty, sum(safety_stock) as safety_qty ");
		sql.append("    from inventory ");
		if (storageId > 0) {
			sql.append("    where storage_id = ? ");
		}
		sql.append("    group by product_id ");
		sql.append(") inv on p.product_id = inv.product_id ");
		sql.append("where NVL(io.in_qty, 0) > 0 or NVL(io.out_qty, 0) > 0 or NVL(inv.cur_qty, 0) > 0 ");
		sql.append("order by (NVL(io.in_qty, 0) + NVL(io.out_qty, 0)) desc, p.product_id asc");

		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql.toString());

			int idx = 1;
			pstmt.setString(idx++, startDate);
			pstmt.setString(idx++, endDate);
			if (storageId > 0) {
				pstmt.setLong(idx++, storageId);
				pstmt.setLong(idx++, storageId);
			}

			rs = pstmt.executeQuery();
			while (rs.next()) {
				HashMap row = new HashMap();
				row.put("product_id", rs.getLong("product_id"));
				row.put("sku_code", rs.getString("sku_code"));
				row.put("brand", rs.getString("brand"));
				row.put("product_name", rs.getString("product_name"));
				row.put("shoe_size", rs.getDouble("shoe_size"));
				row.put("color", rs.getString("color"));
				row.put("in_cnt", rs.getLong("in_cnt"));
				row.put("in_qty", rs.getLong("in_qty"));
				row.put("out_cnt", rs.getLong("out_cnt"));
				row.put("out_qty", rs.getLong("out_qty"));
				row.put("cur_qty", rs.getLong("cur_qty"));
				row.put("safety_qty", rs.getLong("safety_qty"));
				list.add(row);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null) rs.close();
				if (pstmt != null) pstmt.close();
				if (conn != null) conn.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return list;
	} // getProductIoStats

	// 입출고 통계 조회 (3. 일별 입출고 추이 집계)
	public ArrayList getDailyIoStats(long storageId, String startDate, String endDate) {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		ArrayList list = new ArrayList();

		StringBuilder sql = new StringBuilder();
		sql.append("select TO_CHAR(created_at, 'YYYY-MM-DD') as io_date, ");
		sql.append("       NVL(sum(case when io_type = 'IN' then quantity else 0 end), 0) as in_qty, ");
		sql.append("       NVL(sum(case when io_type = 'OUT' then quantity else 0 end), 0) as out_qty ");
		sql.append("from stock_io ");
		sql.append("where created_at >= TO_DATE(?, 'YYYY-MM-DD') ");
		sql.append("  and created_at < TO_DATE(?, 'YYYY-MM-DD') + 1 ");
		if (storageId > 0) {
			sql.append("  and storage_id = ? ");
		}
		sql.append("group by TO_CHAR(created_at, 'YYYY-MM-DD') ");
		sql.append("order by io_date desc");

		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql.toString());
			pstmt.setString(1, startDate);
			pstmt.setString(2, endDate);
			if (storageId > 0) {
				pstmt.setLong(3, storageId);
			}

			rs = pstmt.executeQuery();
			while (rs.next()) {
				HashMap row = new HashMap();
				long inQty = rs.getLong("in_qty");
				long outQty = rs.getLong("out_qty");
				row.put("io_date", rs.getString("io_date"));
				row.put("in_qty", inQty);
				row.put("out_qty", outQty);
				row.put("net_qty", inQty - outQty);
				list.add(row);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null) rs.close();
				if (pstmt != null) pstmt.close();
				if (conn != null) conn.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return list;
	} // getDailyIoStats

	// 창고별 기간 내 입출고 수량 집계
	public ArrayList<HashMap<String, Object>> getStorageIoStats(long storageId, String startDate, String endDate) {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		ArrayList<HashMap<String, Object>> list = new ArrayList<HashMap<String, Object>>();

		String sql = "select s.storage_id, s.storage_name, "
				+ "NVL(sum(case when io.io_type = 'IN' then io.quantity else 0 end), 0) as in_qty, "
				+ "NVL(sum(case when io.io_type = 'OUT' then io.quantity else 0 end), 0) as out_qty "
				+ "from storage s left join stock_io io on s.storage_id = io.storage_id "
				+ "and io.created_at >= TO_DATE(?, 'YYYY-MM-DD') "
				+ "and io.created_at < TO_DATE(?, 'YYYY-MM-DD') + 1 ";
		if(storageId > 0){
			sql += "where s.storage_id = ? ";
		}
		sql += "group by s.storage_id, s.storage_name order by s.storage_id";

		try{
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, startDate);
			pstmt.setString(2, endDate);
			if(storageId > 0){
				pstmt.setLong(3, storageId);
			}
			rs = pstmt.executeQuery();
			while(rs.next()){
				HashMap<String, Object> row = new HashMap<String, Object>();
				row.put("storage_id", rs.getLong("storage_id"));
				row.put("storage_name", rs.getString("storage_name"));
				row.put("in_qty", rs.getLong("in_qty"));
				row.put("out_qty", rs.getLong("out_qty"));
				list.add(row);
			}
		}catch(SQLException e){
			e.printStackTrace();
			return null;
		}finally{
			try{
				if(rs != null) rs.close();
			}catch(SQLException e){
				e.printStackTrace();
			}
			try{
				if(pstmt != null) pstmt.close();
			}catch(SQLException e){
				e.printStackTrace();
			}
			try{
				if(conn != null) conn.close();
			}catch(SQLException e){
				e.printStackTrace();
			}
		}
		return list;
	} // getStorageIoStats

}
