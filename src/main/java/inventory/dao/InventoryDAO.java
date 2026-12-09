package inventory.dao;

import java.sql.*;
import java.util.ArrayList;

import common.DBConnection;
import inventory.bean.InventoryBean;
import inventory.bean.ReceiptBean;

public class InventoryDAO {

	private static final InventoryDAO instance = new InventoryDAO();

	private InventoryDAO() {
	}

	public static InventoryDAO getInstance() {
		return instance;
	}

	// 초기 재고 행 생성

	// 전체 재고 조회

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

		return lists;
	}

	// 상품별 재고 상세 조회 

	// 부족 재고 조회 

	// 안전 재고 기준 변경 

	// 입고에 따른 재고 증가
	public int increaseQuantity(Connection conn, ReceiptBean rb) throws SQLException{

	    PreparedStatement pstmt = null;
	    
	    String sql = "update inventory "
	               + "set quantity = quantity + ?, "
	               + "updated_at = sysdate "
	               + "where storage_id = ? "
	               + "and product_id = ?";

	    int cnt = -1;

	    try{

	        pstmt = conn.prepareStatement(sql);

	        pstmt.setLong(1, rb.getOrder_quantity());
	        pstmt.setLong(2, rb.getStorage_id());
	        pstmt.setLong(3, rb.getProduct_id());

	        cnt = pstmt.executeUpdate();

	    }finally{
	        if(pstmt != null){
	            pstmt.close();
	        }

	    }
	    return cnt;

	}//increaseQuantity
	

	// 출고에 따른 재고 감소

	// 출고 가능 수량 검사

}