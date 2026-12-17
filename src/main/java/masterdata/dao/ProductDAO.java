package masterdata.dao;

import java.sql.*;
import java.util.ArrayList;
import common.DBConnection;
import masterdata.bean.ProductBean;

public class ProductDAO {

	private static final ProductDAO instance = new ProductDAO();

	private ProductDAO() {
	}

	public static ProductDAO getInstance() {
		return instance;
	}

	// 상품 등록
	public int insertProduct(ProductBean pb, String user_id) {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		int cnt = -1;
		int permission = 0;

		long supplyId = 0;
		long managerSupplyId = 0;

		boolean oldAutoCommit = true;

		if(!isValidProduct(pb) || user_id == null || user_id.trim().equals("")) {
			return -1;
		}
		try {
			conn = DBConnection.getInstance().getConnection();

			oldAutoCommit = conn.getAutoCommit();
			conn.setAutoCommit(false);

			// 로그인 사용자 권한 확인
			permission = getActivePermission(conn, user_id);

			if(permission != 1 && permission != 2) {
				conn.rollback();
				return -2;
			}
			// 공급업체 담당자는 본인 소속 업체로 등록
			if(permission == 2) {
				managerSupplyId = getManagerSupplyId(conn, user_id);
				if(managerSupplyId <= 0) {
					conn.rollback();
					return -2;
				}
				supplyId = managerSupplyId;
			} else {
				supplyId = pb.getSupply_id();
				if(supplyId <= 0) {
					conn.rollback();
					return -5;
				}
			}
			// 공급업체 활성 상태 확인
			if(!isActiveSupplier(conn, supplyId)) {
				conn.rollback();
				return -5;
			}
			// SKU 중복 확인
			if(isSkuDuplicate(conn, pb.getSku_code(), 0)) {
				conn.rollback();
				return -3;
			}
			// 브랜드, 모델, 사이즈, 색상 중복 확인
			if(isProductDuplicate(conn, pb, 0)) {
				conn.rollback();
				return -4;
			}
			// 상품 등록
			String sql = "insert into products "
					+ "(product_id, supply_id, product_name, brand, "
					+ "model_code, shoe_size, color, sku_code, "
					+ "supply_price, description, status) "
					+ "values(products_seq.nextval, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Y')";

			pstmt = conn.prepareStatement(sql);

			pstmt.setLong(1, supplyId);
			pstmt.setString(2, pb.getProduct_name().trim());
			pstmt.setString(3, pb.getBrand().trim());
			pstmt.setString(4, pb.getModel_code().trim());
			pstmt.setDouble(5, pb.getShoe_size());
			pstmt.setString(6, pb.getColor().trim());
			pstmt.setString(7, pb.getSku_code().trim());

			if(pb.getSupply_price() == null) {
				pstmt.setNull(8, Types.NUMERIC);
			} else {
				pstmt.setLong(8, pb.getSupply_price());
			}

			pstmt.setString(9, pb.getDescription());

			cnt = pstmt.executeUpdate();

			if(cnt == 1) {
				conn.commit();
			} else {
				conn.rollback();
				cnt = 0;
			}
		} catch(SQLException e) {
			e.printStackTrace();
			try {
				if(conn != null) {
					conn.rollback();
				}
			} catch(SQLException ex) {
				ex.printStackTrace();
			}
			cnt = -1;
		}finally {
			
			try {
				if(rs != null) rs.close();
			} catch(SQLException e) {
				e.printStackTrace();
			}
			try {
				if(pstmt != null) pstmt.close();
			} catch(SQLException e) {
				e.printStackTrace();
			}
			try {
				if(conn != null) {
					conn.setAutoCommit(oldAutoCommit);
					conn.close();
				}
			} catch(SQLException e) {
				e.printStackTrace();
			}
		}
		
		return cnt;
	}

	// 상품 정보 수정
	public int updateProduct(ProductBean pb, String user_id) {

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		int cnt = -1;
		int permission = 0;

		long productSupplyId = 0;
		long managerSupplyId = 0;

		String productStatus = "";

		String oldBrand = "";
		String oldModelCode = "";
		String oldColor = "";
		String oldSkuCode = "";

		double oldShoeSize = 0;

		boolean oldAutoCommit = true;

		if(!isValidProduct(pb) || pb.getProduct_id() <= 0
				|| user_id == null || user_id.trim().equals("")) {
			return -1;
		}
		try {
			conn = DBConnection.getInstance().getConnection();

			oldAutoCommit = conn.getAutoCommit();
			conn.setAutoCommit(false);

			// 로그인 사용자 권한 확인
			permission = getActivePermission(conn, user_id);

			if(permission != 1 && permission != 2) {
				conn.rollback();
				return -2;
			}
			// 수정할 상품 조회 및 잠금
			String sql = "select supply_id, status, brand, model_code, "
					+ "shoe_size, color, sku_code "
					+ "from products where product_id=? for update";

			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, pb.getProduct_id());

			rs = pstmt.executeQuery();

			if(rs.next()) {

				productSupplyId = rs.getLong("supply_id");
				productStatus = rs.getString("status");

				oldBrand = rs.getString("brand");
				oldModelCode = rs.getString("model_code");
				oldShoeSize = rs.getDouble("shoe_size");
				oldColor = rs.getString("color");
				oldSkuCode = rs.getString("sku_code");
			} else {

				rs.close();
				rs = null;
				pstmt.close();
				pstmt = null;

				conn.rollback();
				return 0;
			}
			rs.close();
			rs = null;
			pstmt.close();
			pstmt = null;

			if(!"Y".equals(productStatus)) {
				conn.rollback();
				return 0;
			}
			// 공급업체 담당자 소속 확인
			if(permission == 2) {

				managerSupplyId = getManagerSupplyId(conn, user_id);

				if(managerSupplyId <= 0 || productSupplyId != managerSupplyId) {
					conn.rollback();
					return -2;
				}
			}
			// 공급업체 활성 상태 확인
			if(!isActiveSupplier(conn, productSupplyId)) {
				conn.rollback();
				return -5;
			}
			// 거래 이력 확인
			boolean history = hasProductHistory(conn, pb.getProduct_id());

			if(history) {
				// 거래 이력이 있으면 주요 상품 정보 변경 제한
				if(!oldBrand.equals(pb.getBrand().trim())
						|| !oldModelCode.equals(pb.getModel_code().trim())
						|| Double.compare(oldShoeSize, pb.getShoe_size()) != 0
						|| !oldColor.equals(pb.getColor().trim())
						|| !oldSkuCode.equals(pb.getSku_code().trim())) {

					conn.rollback();
					return -6;
				}
			}
			// SKU 중복 확인 (현재 상품 제외)
			if(isSkuDuplicate(conn, pb.getSku_code(), pb.getProduct_id())) {
				conn.rollback();
				return -3;
			}
			// 상품 조합 중복 확인 (현재 상품 제외)
			if(isProductDuplicate(conn, pb, pb.getProduct_id())) {
				conn.rollback();
				return -4;
			}
			// 상품 정보 수정
			// 공급업체 번호와 상품 상태는 변경하지 않음
			sql = "update products set "
					+ "product_name=?, brand=?, model_code=?, shoe_size=?, "
					+ "color=?, sku_code=?, supply_price=?, description=? "
					+ "where product_id=? and status='Y'";

			pstmt = conn.prepareStatement(sql);

			pstmt.setString(1, pb.getProduct_name().trim());
			pstmt.setString(2, pb.getBrand().trim());
			pstmt.setString(3, pb.getModel_code().trim());
			pstmt.setDouble(4, pb.getShoe_size());
			pstmt.setString(5, pb.getColor().trim());
			pstmt.setString(6, pb.getSku_code().trim());

			if(pb.getSupply_price() == null) {
				pstmt.setNull(7, Types.NUMERIC);
			} else {
				pstmt.setLong(7, pb.getSupply_price());
			}

			pstmt.setString(8, pb.getDescription());
			pstmt.setLong(9, pb.getProduct_id());

			cnt = pstmt.executeUpdate();

			if(cnt == 1) {
				conn.commit();
			} else {
				conn.rollback();
				cnt = 0;
			}
		} catch(SQLException e) {
			e.printStackTrace();
			try {
				if(conn != null) {
					conn.rollback();
				}
			} catch(SQLException ex) {
				ex.printStackTrace();
			}
			cnt = -1;
			
		}finally {
			try {
				if(rs != null) rs.close();
			} catch(SQLException e) {
				e.printStackTrace();
			}
			try {
				if(pstmt != null) pstmt.close();
			} catch(SQLException e) {
				e.printStackTrace();
			}
			try {
				if(conn != null) {
					conn.setAutoCommit(oldAutoCommit);
					conn.close();
				}
			} catch(SQLException e) {
				e.printStackTrace();
			}
		}
		
		return cnt;
		
	}
	// 상품 정보 입력값 확인
	private boolean isValidProduct(ProductBean pb) {

		if(pb == null) {
			return false;
		}
		if(pb.getProduct_name() == null || pb.getProduct_name().trim().equals("")
				|| pb.getBrand() == null || pb.getBrand().trim().equals("")
				|| pb.getModel_code() == null || pb.getModel_code().trim().equals("")
				|| pb.getColor() == null || pb.getColor().trim().equals("")
				|| pb.getSku_code() == null || pb.getSku_code().trim().equals("")) {
			return false;
		}

		if(pb.getProduct_name().trim().length() > 300
				|| pb.getBrand().trim().length() > 180
				|| pb.getModel_code().trim().length() > 50
				|| pb.getColor().trim().length() > 150
				|| pb.getSku_code().trim().length() > 60) {
			return false;
		}

		if(Double.isNaN(pb.getShoe_size()) || Double.isInfinite(pb.getShoe_size())
				|| pb.getShoe_size() <= 0 || pb.getShoe_size() > 9999.9) {
			return false;
		}

		if(pb.getSupply_price() != null
				&& (pb.getSupply_price() < 0 || pb.getSupply_price() > 999999999999L)) {
			return false;
		}

		if(pb.getDescription() != null && pb.getDescription().length() > 1500) {
			return false;
		}

		return true;
	}
	
	// 활성 사용자 권한 조회
	private int getActivePermission(Connection conn, String user_id) throws SQLException {
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		int permission = 0;

		try {
			String sql = "select permission from users "
					+ "where user_id=? and status='Y' for update";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, user_id);

			rs = pstmt.executeQuery();

			if(rs.next()) {
				permission = rs.getInt("permission");
			}
		}finally {
			if(rs != null) rs.close();
			if(pstmt != null) pstmt.close();
		}
		
		return permission;
		
	}
	// 공급업체 담당자의 소속 공급업체 조회
	private long getManagerSupplyId(Connection conn, String user_id) throws SQLException {

		PreparedStatement pstmt = null;
		ResultSet rs = null;

		long supplyId = 0;

		try {
			String sql = "select supply_id from supply_manager where user_id=?";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, user_id);

			rs = pstmt.executeQuery();

			if(rs.next()) {
				supplyId = rs.getLong("supply_id");
			}

		} finally {
			if(rs != null) rs.close();
			if(pstmt != null) pstmt.close();
		}

		return supplyId;
		
	}
	// 공급업체 활성 상태 확인
	private boolean isActiveSupplier(Connection conn, long supply_id) throws SQLException {

		PreparedStatement pstmt = null;
		ResultSet rs = null;

		boolean result = false;

		try {
			String sql = "select supply_id from suppliers "
					+ "where supply_id=? and status='ACTIVE' for update";

			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, supply_id);

			rs = pstmt.executeQuery();

			if(rs.next()) {
				result = true;
			}
		}finally {
			if(rs != null) rs.close();
			if(pstmt != null) pstmt.close();
		}
		
		return result;
		
	}
	// SKU 중복 검사
	private boolean isSkuDuplicate(Connection conn, String sku_code,
			long product_id) throws SQLException {

		PreparedStatement pstmt = null;
		ResultSet rs = null;

		boolean result = false;

		try {
			String sql = "select count(*) from products "
					+ "where sku_code=? and product_id<>?";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, sku_code.trim());
			pstmt.setLong(2, product_id);

			rs = pstmt.executeQuery();

			if(rs.next() && rs.getInt(1) > 0) {
				result = true;
			}
		}finally {
			if(rs != null) rs.close();
			if(pstmt != null) pstmt.close();
		}
		
		return result;
		
	}
	// 브랜드, 모델, 사이즈, 색상 중복 검사
	private boolean isProductDuplicate(Connection conn, ProductBean pb,
			long product_id) throws SQLException {

		PreparedStatement pstmt = null;
		ResultSet rs = null;

		boolean result = false;

		try {
			String sql = "select count(*) from products "
					+ "where brand=? and model_code=? "
					+ "and shoe_size=? and color=? "
					+ "and product_id<>?";

			pstmt = conn.prepareStatement(sql);

			pstmt.setString(1, pb.getBrand().trim());
			pstmt.setString(2, pb.getModel_code().trim());
			pstmt.setDouble(3, pb.getShoe_size());
			pstmt.setString(4, pb.getColor().trim());
			pstmt.setLong(5, product_id);

			rs = pstmt.executeQuery();

			if(rs.next() && rs.getInt(1) > 0) {
				result = true;
			}

		}finally {
			if(rs != null) rs.close();
			if(pstmt != null) pstmt.close();
		}

		return result;
		
	}


	// 상품 거래 이력 확인
	private boolean hasProductHistory(Connection conn, long product_id) throws SQLException {

		PreparedStatement pstmt = null;
		ResultSet rs = null;

		boolean result = false;

		try {
			String sql = "select count(*) from purchase_orders "
					+ "where product_id=?";

			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, product_id);

			rs = pstmt.executeQuery();

			if(rs.next() && rs.getInt(1) > 0) {
				result = true;
			}

			rs.close();
			rs = null;
			pstmt.close();
			pstmt = null;

			if(!result) {

				sql = "select count(*) from stock_io where product_id=?";

				pstmt = conn.prepareStatement(sql);
				pstmt.setLong(1, product_id);

				rs = pstmt.executeQuery();

				if(rs.next() && rs.getInt(1) > 0) {
					result = true;
				}
			}

		}finally {
			if(rs != null) rs.close();
			if(pstmt != null) pstmt.close();
		}
		
		return result;
		
	}

	// 상품 비활성화
	public int deactivateProduct(long product_id, String user_id) {

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		int cnt = -1;
		int permission = 0;

		long productSupplyId = 0;
		long managerSupplyId = 0;

		String userStatus = "";
		String productStatus = "";

		boolean oldAutoCommit = true;

		try {
			conn = DBConnection.getInstance().getConnection();

			oldAutoCommit = conn.getAutoCommit();
			conn.setAutoCommit(false);

			// 로그인 사용자 권한 확인
			String sql = "select permission, status "
					+ "from users where user_id=?";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, user_id);

			rs = pstmt.executeQuery();

			if(rs.next()) {
				permission = rs.getInt("permission");
				userStatus = rs.getString("status");
			}
			else {
				rs.close();
				rs = null;
				pstmt.close();
				pstmt = null;

				conn.rollback();
				return -2;
			}
			rs.close();
			rs = null;
			pstmt.close();
			pstmt = null;

			if(!"Y".equals(userStatus)
					|| (permission != 1 && permission != 2)) {
				conn.rollback();
				return -2;
			}
			// 상품 정보 확인
			sql = "select supply_id, status "
					+ "from products where product_id=?";

			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, product_id);

			rs = pstmt.executeQuery();

			if(rs.next()) {
				productSupplyId = rs.getLong("supply_id");
				productStatus = rs.getString("status");
			}
			else {
				rs.close();
				rs = null;
				pstmt.close();
				pstmt = null;

				conn.rollback();
				return 0;
			}
			rs.close();
			rs = null;
			pstmt.close();
			pstmt = null;

			if(!"Y".equals(productStatus)) {
				conn.rollback();
				return 0;
			}
			// 공급업체 소속 확인
			if(permission == 2) {
				sql = "select supply_id "
						+ "from supply_manager where user_id=?";

				pstmt = conn.prepareStatement(sql);
				pstmt.setString(1, user_id);

				rs = pstmt.executeQuery();

				if(rs.next()) {
					managerSupplyId = rs.getLong("supply_id");
				}
				else {
					rs.close();
					rs = null;
					pstmt.close();
					pstmt = null;

					conn.rollback();
					return -2;
				}
				rs.close();
				rs = null;
				pstmt.close();
				pstmt = null;

				// 본인 업체의 상품인지 확인
				if(productSupplyId != managerSupplyId) {
					conn.rollback();
					return -2;
				}
			}
			// 상품 비활성화
			if(permission == 1) {

				sql = "update products "
						+ "set status='N' "
						+ "where product_id=? and status='Y'";

				pstmt = conn.prepareStatement(sql);
				pstmt.setLong(1, product_id);
			}
			else {
				sql = "update products "
						+ "set status='N' "
						+ "where product_id=? and status='Y' "
						+ "and supply_id=?";

				pstmt = conn.prepareStatement(sql);
				pstmt.setLong(1, product_id);
				pstmt.setLong(2, managerSupplyId);
			}
			cnt = pstmt.executeUpdate();

			if(cnt == 1) {
				conn.commit();
			}
			else {
				conn.rollback();
				cnt = 0;
			}
		} catch(SQLException e) {
			e.printStackTrace();
			try {
				if(conn != null) {
					conn.rollback();
				}
			} catch(SQLException ex) {
				ex.printStackTrace();
			}
			cnt = -1;
			
		}finally {
			try {
				if(rs != null) rs.close();
			} catch(SQLException e) {
				e.printStackTrace();
			}
			try {
				if(pstmt != null) pstmt.close();
			} catch(SQLException e) {
				e.printStackTrace();
			}
			try {
				if(conn != null) {
					conn.setAutoCommit(oldAutoCommit);
					conn.close();
				}
			} catch(SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	}



	// 상품 재활성화
	public int activateProduct(long product_id, String user_id){

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		int cnt = -1;

		if(product_id <= 0 || user_id == null || user_id.trim().equals("")){
			return -1;
		}

		try {
			conn = DBConnection.getInstance().getConnection();

			// 관리자 권한 확인
			String sql = "select permission from users "
					+ "where user_id=? and status='Y' and permission=1";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, user_id);
			rs = pstmt.executeQuery();

			if(!rs.next()){
				return -2;
			}

			rs.close();
			rs = null;
			pstmt.close();
			pstmt = null;

			// 계약 중인 공급업체의 비활성 상품만 재활성화
			sql = "update products p set status='Y' "
					+ "where p.product_id=? and p.status='N' "
					+ "and exists (select 1 from suppliers s "
					+ "where s.supply_id=p.supply_id and s.status='ACTIVE') "
					+ "and exists (select 1 from users u "
					+ "where u.user_id=? and u.status='Y' and u.permission=1)";

			pstmt = conn.prepareStatement(sql);
			
			pstmt.setLong(1, product_id);
			pstmt.setString(2, user_id);

			cnt = pstmt.executeUpdate();

			if(!conn.getAutoCommit()){
				conn.commit();
			}

		}catch(Exception e) {
			e.printStackTrace();
			cnt = -1;
			try {
				if(conn != null && !conn.getAutoCommit()){
					conn.rollback();
				}
			}catch(SQLException ex) {
				ex.printStackTrace();
			}
			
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
		
		return cnt;

	}//activateProduct

	// 상품 목록 조회

	// 상품 상세 조회

	// 상품 목록과 상세에서 사용하는 발주 가능 조건
	private static final String ORDERABLE_PRODUCT = "and p.status = 'Y' "
			+ "and s.status = 'ACTIVE' "
			+ "and s.contract_start_at is not null "
			+ "and trunc(sysdate) >= trunc(s.contract_start_at) "
			+ "and (s.contract_end_at is null "
			+ "or trunc(sysdate) <= trunc(s.contract_end_at)) ";


    // 기존 상품 목록 조회 메서드 유지
    public ArrayList<ProductBean> getProductList(
            String keyword, String status,
            Long supply_id_filter, boolean onlyOrderable) {

        return getProductList(
            keyword, status, null, null, supply_id_filter, onlyOrderable
        );
    }

    // 상품 목록 조회 및 검색 (사이즈, 색상 검색 추가)
    public ArrayList<ProductBean> getProductList(
            String keyword, String status,
            Double shoeSize, String color,
            Long supply_id_filter, boolean onlyOrderable) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<ProductBean> list = new ArrayList<ProductBean>();

        StringBuilder sql = new StringBuilder(
            "select p.product_id, p.supply_id, p.product_name, p.brand, " +
            "p.model_code, p.shoe_size, p.color, p.sku_code, " +
            "p.supply_price, p.description, p.status " +
            "from products p join suppliers s " +
            "on p.supply_id = s.supply_id where 1=1 "
        );
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("and (p.product_name like ? or p.brand like ? "
                     + "or p.model_code like ? or p.sku_code like ?) ");
        }
        if (status != null && !status.trim().isEmpty()) {
            sql.append("and p.status = ? ");
        }
        if (shoeSize != null) {
            sql.append("and p.shoe_size = ? ");
        }
        if (color != null && !color.trim().isEmpty()) {
            sql.append("and p.color like ? ");
        }
        if (supply_id_filter != null) {
            sql.append("and p.supply_id = ? ");
        }
        if (onlyOrderable) {
            sql.append(ORDERABLE_PRODUCT);
        }

        sql.append("order by p.product_id desc");

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;

            if (keyword != null && !keyword.trim().isEmpty()) {
                String kw = "%" + keyword.trim() + "%";

                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
            }
            if (status != null && !status.trim().isEmpty()) {
                pstmt.setString(idx++, status.trim());
            }
            if (shoeSize != null) {
                pstmt.setDouble(idx++, shoeSize);
            }
            if (color != null && !color.trim().isEmpty()) {
                pstmt.setString(idx++, "%" + color.trim() + "%");
            }
            if (supply_id_filter != null) {
                pstmt.setLong(idx++, supply_id_filter);
            }

            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }finally {
            close(rs, pstmt, conn);
        }
        
        return list;
    }

    // 상품 목록 조회 및 검색 (사이즈, 색상 검색 추가)
    public int getProductCount(
            String keyword, String status,
            Double shoeSize, String color,
            Long supply_id_filter, boolean onlyOrderable) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        int count = -1;

        StringBuilder sql = new StringBuilder(
            "select count(*) as cnt from products p join suppliers s " +
            "on p.supply_id = s.supply_id where 1=1 "
        );
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("and (p.product_name like ? or p.brand like ? "
                     + "or p.model_code like ? or p.sku_code like ?) ");
        }
        if (status != null && !status.trim().isEmpty()) {
            sql.append("and p.status = ? ");
        }
        if (shoeSize != null) {
            sql.append("and p.shoe_size = ? ");
        }
        if (color != null && !color.trim().isEmpty()) {
            sql.append("and p.color like ? ");
        }
        if (supply_id_filter != null) {
            sql.append("and p.supply_id = ? ");
        }
        if (onlyOrderable) {
            sql.append(ORDERABLE_PRODUCT);
        }



        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;

            if (keyword != null && !keyword.trim().isEmpty()) {
                String kw = "%" + keyword.trim() + "%";

                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
            }
            if (status != null && !status.trim().isEmpty()) {
                pstmt.setString(idx++, status.trim());
            }
            if (shoeSize != null) {
                pstmt.setDouble(idx++, shoeSize);
            }
            if (color != null && !color.trim().isEmpty()) {
                pstmt.setString(idx++, "%" + color.trim() + "%");
            }
            if (supply_id_filter != null) {
                pstmt.setLong(idx++, supply_id_filter);
            }

            rs = pstmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt("cnt");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }finally {
            close(rs, pstmt, conn);
        }
        
        return count;
    }

    // 상품 목록 조회 및 검색 (사이즈, 색상 검색 추가)
    public ArrayList<ProductBean> getProductList(
            String keyword, String status,
            Double shoeSize, String color,
            Long supply_id_filter, boolean onlyOrderable, int startRow, int endRow) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<ProductBean> list = new ArrayList<ProductBean>();

        StringBuilder sql = new StringBuilder(
            "select p.product_id, p.supply_id, p.product_name, p.brand, " +
            "p.model_code, p.shoe_size, p.color, p.sku_code, " +
            "p.supply_price, p.description, p.status " +
            "from products p join suppliers s " +
            "on p.supply_id = s.supply_id where 1=1 "
        );
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("and (p.product_name like ? or p.brand like ? "
                     + "or p.model_code like ? or p.sku_code like ?) ");
        }
        if (status != null && !status.trim().isEmpty()) {
            sql.append("and p.status = ? ");
        }
        if (shoeSize != null) {
            sql.append("and p.shoe_size = ? ");
        }
        if (color != null && !color.trim().isEmpty()) {
            sql.append("and p.color like ? ");
        }
        if (supply_id_filter != null) {
            sql.append("and p.supply_id = ? ");
        }
        if (onlyOrderable) {
            sql.append(ORDERABLE_PRODUCT);
        }

        sql.append("order by p.product_id desc");

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement("select * from (select rownum as rank, t.* from ("
                + sql.toString() + ") t) where rank between ? and ? order by rank");

            int idx = 1;

            if (keyword != null && !keyword.trim().isEmpty()) {
                String kw = "%" + keyword.trim() + "%";

                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
                pstmt.setString(idx++, kw);
            }
            if (status != null && !status.trim().isEmpty()) {
                pstmt.setString(idx++, status.trim());
            }
            if (shoeSize != null) {
                pstmt.setDouble(idx++, shoeSize);
            }
            if (color != null && !color.trim().isEmpty()) {
                pstmt.setString(idx++, "%" + color.trim() + "%");
            }
            if (supply_id_filter != null) {
                pstmt.setLong(idx++, supply_id_filter);
            }

            pstmt.setInt(idx++, startRow);
            pstmt.setInt(idx, endRow);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }finally {
            close(rs, pstmt, conn);
        }
        
        return list;
    }

	// 상품 상세 조회
	public ProductBean getProduct(long product_id) {
		return getProduct(product_id, false);
	}

	public ProductBean getProduct(long product_id, boolean onlyOrderable) {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		ProductBean pb = null;

		String sql = "select p.product_id, p.supply_id, p.product_name, p.brand, "
				+ "p.model_code, p.shoe_size, p.color, p.sku_code, p.supply_price, p.description, p.status "
				+ "from products p join suppliers s on p.supply_id = s.supply_id "
				+ "where p.product_id = ? ";
		
		//? 
		if (onlyOrderable) {
			sql += ORDERABLE_PRODUCT;
		}

		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, product_id);
			rs = pstmt.executeQuery();

			if (rs.next()) {
				pb = mapRow(rs);
			}
			
		} catch (SQLException e) {
			e.printStackTrace();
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
		
		return pb;
	} //getProduct

	// 거래 이력(발주/입출고) 존재 여부 확인
	public boolean hasTradeHistory(long product_id) {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		boolean hasHistory = false;

		String sql = "select (select count(*) from purchase_orders where product_id=?) + "
				   + "       (select count(*) from stock_io where product_id=?) from dual";

		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, product_id);
			pstmt.setLong(2, product_id);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				hasHistory = rs.getInt(1) > 0;
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, pstmt, conn);
		}
		return hasHistory;
	}

	private ProductBean mapRow(ResultSet rs) throws SQLException {
		ProductBean pb = new ProductBean();
		pb.setProduct_id(rs.getLong("product_id"));
		pb.setSupply_id(rs.getLong("supply_id"));
		pb.setProduct_name(rs.getString("product_name"));
		pb.setBrand(rs.getString("brand"));
		pb.setModel_code(rs.getString("model_code"));
		pb.setShoe_size(rs.getDouble("shoe_size"));
		pb.setColor(rs.getString("color"));
		pb.setSku_code(rs.getString("sku_code"));
		long price = rs.getLong("supply_price");
		pb.setSupply_price(rs.wasNull() ? null : Long.valueOf(price));
		pb.setDescription(rs.getString("description"));
		pb.setStatus(rs.getString("status"));
		return pb;
	}

	private void close(ResultSet rs, PreparedStatement pstmt, Connection conn) {
		try { if (rs != null) rs.close(); } catch (SQLException e) { e.printStackTrace(); }
		try { if (pstmt != null) pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
		try { if (conn != null) conn.close(); } catch (SQLException e) { e.printStackTrace(); }
	}
}
