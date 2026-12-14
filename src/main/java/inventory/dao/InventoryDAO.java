package inventory.dao;

import java.sql.*;
import java.util.ArrayList;

import common.DBConnection;
import inventory.bean.InventoryBean;
import inventory.bean.ReceiptBean;
import purchase.dao.PurchaseOrderDAO;

public class InventoryDAO {

	private static final InventoryDAO instance = new InventoryDAO();

	private InventoryDAO() {
	}

	public static InventoryDAO getInstance() {
		return instance;
	}
	
	// 재고 조회 결과를 InventoryBean으로 
	public InventoryBean makeInventoryBean(ResultSet rs) throws SQLException {
		InventoryBean ib = new InventoryBean();

	    // 재고 정보
	    ib.setStorage_id(rs.getLong("storage_id"));
	    ib.setProduct_id(rs.getLong("product_id"));
	    ib.setQuantity(rs.getLong("quantity"));
	    ib.setSafety_stock(rs.getLong("safety_stock"));
	    ib.setUpdated_at(rs.getTimestamp("updated_at"));

	    // 화면 출력용 정보
	    ib.setProduct_name(rs.getString("product_name"));
	    ib.setStorage_name(rs.getString("storage_name"));

	    return ib;
		
	}

	// 초기 재고 행 생성

	// 전체 재고 조회
	public ArrayList<InventoryBean> getInventoryList(){
		
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		
		String sql = "select i.storage_id , i.product_id , "
				+ "i.quantity , i.safety_stock , i.updated_at , "
				+ "p.product_name , st.storage_name "
				+ "from inventory i "
				+ "join products p on i.product_id = p.product_id "
				+ "join storage st on i.storage_id = st.storage_id "
				+ "order by i.storage_id , i.product_id ";
		
		ArrayList<InventoryBean> lists = new ArrayList<InventoryBean>();
		
		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);
			
			rs = pstmt.executeQuery();
			
			while(rs.next()) {
				InventoryBean ib = new InventoryBean();
				ib = makeInventoryBean(rs);
				
				lists.add(ib);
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
		
		return lists;
	} //getInventoryList
	
	// 담당 창고 재고 조회
	public ArrayList<InventoryBean> getInventoryListByStorage(long storage_id){
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		
		String sql = "select i.storage_id , i.product_id , "
	               + "i.quantity , i.safety_stock , i.updated_at , "
	               + "p.product_name , st.storage_name "
	               + "from inventory i "
	               + "join products p on i.product_id = p.product_id "
	               + "join storage st on i.storage_id = st.storage_id "
	               + "where i.storage_id = ? "
	               + "order by i.product_id";
		
		ArrayList<InventoryBean> lists = new ArrayList<InventoryBean>();
		
		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, storage_id);
			
			rs = pstmt.executeQuery();
			
			while(rs.next()) {
				InventoryBean ib = new InventoryBean();
				ib = makeInventoryBean(rs);
				
				lists.add(ib);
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
		
		return lists;
	}// getInventoryListByStorage
	
	// 창고별 재고 조회
	public ArrayList<InventoryBean> selectInvenByStorage(String storage_id) {
		ArrayList<InventoryBean> lists = new ArrayList<InventoryBean>();

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			String sql = "select i.product_id, i.quantity, i.safety_stock, i.updated_at, "
					+ "       p.product_name "
					+ "from inventory i "
					+ "join products p on i.product_id = p.product_id "
					+ "where i.storage_id = ? "
					+ "order by i.product_id";

			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, storage_id);

			rs = pstmt.executeQuery();

			while (rs.next()) {
				InventoryBean bean = new InventoryBean();

				bean.setProduct_id(rs.getLong("product_id"));
				bean.setQuantity(rs.getLong("quantity"));
				bean.setSafety_stock(rs.getLong("safety_stock"));
				bean.setUpdated_at(rs.getTimestamp("updated_at"));
				bean.setProduct_name(rs.getString("product_name"));

				lists.add(bean);
			}

		} catch (SQLException e) {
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
			} catch (SQLException e) {
				e.printStackTrace();
			}
		} //selectInvenByStorage

		return lists;
	}

	// 상품별 재고 상세 조회 
	public InventoryBean getInventoryDetail(long storage_id , long product_id) {
		
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		
		String sql = "select i.storage_id , i.product_id , "
	               + "i.quantity , i.safety_stock , i.updated_at , "
	               + "p.product_name , st.storage_name "
	               + "from inventory i "
	               + "join products p on i.product_id = p.product_id "
	               + "join storage st on i.storage_id = st.storage_id "
	               + "where i.storage_id = ? "
	               + "and i.product_id = ?";
		
		InventoryBean ib = null;
		
		try {
			conn = DBConnection.getInstance().getConnection();
			
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setLong(1, storage_id);
	        pstmt.setLong(2, product_id);

	        rs = pstmt.executeQuery();
	        
	        if(rs.next()) {
	        	ib = makeInventoryBean(rs);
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
		
		return ib;
	} //getInventoryDetail

	// 부족 재고 조회 
	public ArrayList<InventoryBean> getLowStockList(long storage_id){
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		
		String sql = "select i.storage_id , i.product_id , "
	               + "i.quantity , i.safety_stock , i.updated_at , "
	               + "p.product_name , st.storage_name "
	               + "from inventory i "
	               + "join products p on i.product_id = p.product_id "
	               + "join storage st on i.storage_id = st.storage_id "
	               + "where i.quantity < i.safety_stock ";
		
		ArrayList<InventoryBean> lists = new ArrayList<InventoryBean>();
		
		// 잘못된 창고 번호 검사
		if(storage_id < 0){
		    return lists;
		}

		// 담당 창고의 부족 재고 조회
		if(storage_id > 0){
		    sql += "and i.storage_id = ? ";
		}

		sql += "order by i.storage_id , i.product_id";
		
		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);

			// 담당 창고 조회인 경우에만 해당됨
			if(storage_id > 0){

			    pstmt.setLong(1, storage_id);

			}

			rs = pstmt.executeQuery();
			
			while(rs.next()) {
				InventoryBean ib = new InventoryBean();
				
				ib = makeInventoryBean(rs);
				
				lists.add(ib);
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
		
		return lists;
	} //getLowStockList
	
	
	// 재고 목록 전체 건수
	public int getInventoryCount(long storage_id, boolean lowStock){
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		
		String sql = "select count(*) as cnt from inventory i "
	               + "join products p on i.product_id = p.product_id "
	               + "join storage st on i.storage_id = st.storage_id "
	               + "where 1=1 ";
        if(lowStock){
            sql += "and i.quantity < i.safety_stock ";
        }
		
		int count = -1;
		
		// 잘못된 창고 번호 검사
		if(storage_id < 0){
		    return 0;
		}

		// 담당 창고의 부족 재고 조회
		if(storage_id > 0){
		    sql += "and i.storage_id = ? ";
		}

		
		
		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);

			// 담당 창고 조회인 경우에만 해당됨
			if(storage_id > 0){

			    pstmt.setLong(1, storage_id);

			}

			rs = pstmt.executeQuery();
			
			if(rs.next()){
                count = rs.getInt("cnt");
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
		
		return count;
	} //getInventoryCount
	
	
	// 재고 목록 페이지 조회
	public ArrayList<InventoryBean> getInventoryList(long storage_id, boolean lowStock, int startRow, int endRow){
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		
		String sql = "select i.storage_id , i.product_id , "
	               + "i.quantity , i.safety_stock , i.updated_at , "
	               + "p.product_name , st.storage_name "
	               + "from inventory i "
	               + "join products p on i.product_id = p.product_id "
	               + "join storage st on i.storage_id = st.storage_id "
	               + "where 1=1 ";
        if(lowStock){
            sql += "and i.quantity < i.safety_stock ";
        }
		
		ArrayList<InventoryBean> lists = new ArrayList<InventoryBean>();
		
		// 잘못된 창고 번호 검사
		if(storage_id < 0){
		    return lists;
		}

		// 담당 창고의 부족 재고 조회
		if(storage_id > 0){
		    sql += "and i.storage_id = ? ";
		}

		sql += "order by i.storage_id , i.product_id";
		
		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement("select * from (select rownum as rank, t.* from ("
                + sql + ") t) where rank between ? and ? order by rank");

			// 담당 창고 조회인 경우에만 해당됨
			if(storage_id > 0){

			    pstmt.setLong(1, storage_id);

			}

			int idx = storage_id > 0 ? 2 : 1;
            pstmt.setInt(idx++, startRow);
            pstmt.setInt(idx, endRow);
            rs = pstmt.executeQuery();
			
			while(rs.next()) {
				InventoryBean ib = new InventoryBean();
				
				ib = makeInventoryBean(rs);
				
				lists.add(ib);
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
				if(conn != null) {
					conn.close();
				}
			}catch(SQLException e) {
				e.printStackTrace();
			}
		}
		
		return lists;
	} //getInventoryList
	
	
	// 안전 재고 기준 변경 
	public int updateSafetyStock(long storage_id, long product_id, 
			long safety_stock, String user_id) {
		
	    PurchaseOrderDAO purchaseDao = PurchaseOrderDAO.getInstance();
		
		Connection conn = null;
		PreparedStatement pstmt = null;
		
		String sql = "update inventory "
	               + "set safety_stock = ? , "
	               + "updated_at = sysdate "
	               + "where storage_id = ? "
	               + "and product_id = ?";
		
		int cnt = -1;
		try {
			conn = DBConnection.getInstance().getConnection();
			
			conn.setAutoCommit(false);
			
			// 담당 창고 관리자 권한 재검사
	        if(!purchaseDao.isValidActor(conn, user_id, 3, storage_id)){
	            conn.rollback();
	            return 0;
	        }
			
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setLong(1, safety_stock);
			pstmt.setLong(2, storage_id);
			pstmt.setLong(3, product_id);
			
			cnt = pstmt.executeUpdate();
			
			if(cnt == 1) { //update 성공
				conn.commit();
			}else { //update 실패
				conn.rollback();
			}
			
		}catch(Exception e) {
			e.printStackTrace();
			// 문제 생기는 경우니까
			cnt = -1;
			// 예외 발생 시 트랜잭션 취소 ???
		    try {
		    	// null이 아닌경우 finally는 무조건 닫게하는거고 이건 rollback 시키는거고
		    	// SQl인셉션 발생하고나서 계정접속이 끊어질경우에도 rollback
		        if(conn != null) {
		            conn.rollback();
		        }

		    }catch(SQLException se) {

		        se.printStackTrace();

		    }
		}finally {
			try {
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
		return cnt;
	} //updateSafetyStock
	
	// 입고에 따른 재고 증가
	public int increaseQuantity(Connection conn, ReceiptBean rb) throws SQLException {

	    PreparedStatement updatePstmt = null;
	    PreparedStatement insertPstmt = null;

	    // 재고행 존재 update
	    String updateSql = "update inventory "
	            + "set quantity = quantity + ?, "
	            + "updated_at = sysdate "
	            + "where storage_id = ? "
	            + "and product_id = ?";

	    // 재고행 없음 insert
	    String insertSql = "insert into inventory "
	            + "(storage_id, product_id, quantity, "
	            + "safety_stock, updated_at) "
	            + "values (?, ?, ?, 0, sysdate)";

	    int cnt = -1;

	    try {

	    	updatePstmt = conn.prepareStatement(updateSql);

	    	updatePstmt.setLong(1, rb.getOrder_quantity());
	    	updatePstmt.setLong(2, rb.getStorage_id());
	    	updatePstmt.setLong(3, rb.getProduct_id());

	        cnt = updatePstmt.executeUpdate();

	        // 기존 재고가 있는 경우
	        if(cnt == 1) {
	            return cnt;
	        }

	        // 재고행이 없는 경우
	        insertPstmt = conn.prepareStatement(insertSql);

	        insertPstmt.setLong(1, rb.getStorage_id());
	        insertPstmt.setLong(2, rb.getProduct_id());
	        insertPstmt.setLong(3, rb.getOrder_quantity());

	        cnt = insertPstmt.executeUpdate();

	    }catch(SQLException e) {

	        // 동시에 다른 입고 요청에서 재고행을 생성한 경우
	        // ORA-00001: 기본키 중복
	        if(e.getErrorCode() == 1 && cnt == 0) {

	            // 기존 UPDATE 재실행
	            cnt = updatePstmt.executeUpdate();

	        }else{

	            // 상위 트랜잭션 메서드로 예외 전달 
	            throw e;

	        }

	    }finally {
	    	try {
	    		if(insertPstmt != null) {
	    			insertPstmt.close();
	    		}
	    		if(updatePstmt != null) {
	    			updatePstmt.close();
	    		}
	    		
	    	}catch(SQLException e) {
	    		e.printStackTrace();
	    	}
	    }

	    return cnt;

	}//increaseQuantity
	
	//출고에 따른 재고 감소
	public int decreaseInventoryForOutbound(Connection conn, long storage_id, long product_id, long outbound_quantity) throws SQLException {
		PreparedStatement pstmt = null;
		String sql = "update inventory "
					  + "set quantity = quantity - ?, updated_at = sysdate "
					  + "where storage_id = ? and product_id = ? and quantity >= ?";

		try {
			pstmt = conn.prepareStatement(sql);

			pstmt.setLong(1, outbound_quantity);
			pstmt.setLong(2, storage_id);
			pstmt.setLong(3, product_id);
			pstmt.setLong(4, outbound_quantity);

			return pstmt.executeUpdate();
		} finally {
			if (pstmt != null) {
				pstmt.close();
			}
		}
	}//decreaseInventoryForOutbound

	// 출고 가능 수량 검사
	public long getAvailableQuantity(long storage_id, long product_id) {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		long quantity = -1;

		String sql = "select quantity from inventory where storage_id = ? and product_id = ?";

		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, storage_id);
			pstmt.setLong(2, product_id);

			rs = pstmt.executeQuery();
			if (rs.next()) {
				quantity = rs.getLong("quantity");
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null)
					rs.close();
				if (pstmt != null)
					pstmt.close();
				if (conn != null)
					conn.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return quantity;
	}// getAvailableQuantity	
	
}