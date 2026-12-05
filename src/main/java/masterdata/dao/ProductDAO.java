package masterdata.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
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

    // 1. 상품 등록
    public int insertProduct(ProductBean pb) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int result = 0;

        String sql = "insert into products (product_id, supply_id, product_name, brand, model_code, "
                   + "shoe_size, color, sku_code, supply_price, description, status) "
                   + "values (products_seq.nextval, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Y')";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, pb.getSupply_id());
            pstmt.setString(2, pb.getProduct_name());
            pstmt.setString(3, pb.getBrand());
            pstmt.setString(4, pb.getModel_code());
            pstmt.setDouble(5, pb.getShoe_size());
            pstmt.setString(6, pb.getColor());
            pstmt.setString(7, pb.getSku_code());
            if (pb.getSupply_price() != null) {
                pstmt.setLong(8, pb.getSupply_price());
            } else {
                pstmt.setNull(8, Types.NUMERIC);
            }
            pstmt.setString(9, pb.getDescription());

            result = pstmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(null, pstmt, conn);
        }
        return result;
    }

    // 2. 상품 목록 조회 및 검색 (권한별 필터 지원)
    public ArrayList<ProductBean> getProductList(String keyword, String status, Long supply_id_filter, boolean onlyOrderable) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        ArrayList<ProductBean> list = new ArrayList<ProductBean>();

        StringBuilder sql = new StringBuilder(
            "select p.product_id, p.supply_id, p.product_name, p.brand, " +
            "       p.model_code, p.shoe_size, p.color, p.sku_code, p.supply_price, p.description, p.status " +
            "from products p join suppliers s on p.supply_id = s.supply_id where 1=1 "
        );

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("and (p.product_name like ? or p.brand like ? or p.model_code like ? or p.sku_code like ?) ");
        }
        if (status != null && !status.trim().isEmpty()) {
            sql.append("and p.status = ? ");
        }
        if (supply_id_filter != null) {
            sql.append("and p.supply_id = ? ");
        }
        if (onlyOrderable) {
            sql.append("and p.status = 'Y' and s.status = 'ACTIVE' ");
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
            if (supply_id_filter != null) {
                pstmt.setLong(idx++, supply_id_filter);
            }

            rs = pstmt.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return list;
    }

    // 3. 상품 상세 조회
    public ProductBean getProduct(long product_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        ProductBean pb = null;

        String sql = "select product_id, supply_id, product_name, brand, "
                   + "       model_code, shoe_size, color, sku_code, supply_price, description, status "
                   + "from products where product_id = ?";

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
        } finally {
            close(rs, pstmt, conn);
        }
        return pb;
    }

    // 4. 상품 정보 수정 (거래 이력 없을 때: 전체 수정)
    public int updateProductAll(ProductBean pb) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int result = 0;

        String sql = "update products set supply_id=?, product_name=?, brand=?, model_code=?, "
                   + "shoe_size=?, color=?, sku_code=?, supply_price=?, description=? "
                   + "where product_id=?";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, pb.getSupply_id());
            pstmt.setString(2, pb.getProduct_name());
            pstmt.setString(3, pb.getBrand());
            pstmt.setString(4, pb.getModel_code());
            pstmt.setDouble(5, pb.getShoe_size());
            pstmt.setString(6, pb.getColor());
            pstmt.setString(7, pb.getSku_code());
            if (pb.getSupply_price() != null) {
                pstmt.setLong(8, pb.getSupply_price());
            } else {
                pstmt.setNull(8, Types.NUMERIC);
            }
            pstmt.setString(9, pb.getDescription());
            pstmt.setLong(10, pb.getProduct_id());

            result = pstmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(null, pstmt, conn);
        }
        return result;
    }

    // 5. 상품 정보 수정 (거래 이력 있을 때: 상품명·공급단가·설명만 수정)
    public int updateProductSafe(ProductBean pb) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int result = 0;

        String sql = "update products set product_name=?, supply_price=?, description=? where product_id=?";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, pb.getProduct_name());
            if (pb.getSupply_price() != null) {
                pstmt.setLong(2, pb.getSupply_price());
            } else {
                pstmt.setNull(2, Types.NUMERIC);
            }
            pstmt.setString(3, pb.getDescription());
            pstmt.setLong(4, pb.getProduct_id());

            result = pstmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(null, pstmt, conn);
        }
        return result;
    }

    // 6. SKU 중복 검사
    public boolean isDuplicateSku(String sku_code, Long exclude_product_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean dup = false;

        String sql = "select count(*) from products where sku_code = ?"
                   + (exclude_product_id != null ? " and product_id <> ?" : "");

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, sku_code);
            if (exclude_product_id != null) {
                pstmt.setLong(2, exclude_product_id);
            }
            rs = pstmt.executeQuery();
            if (rs.next()) {
                dup = rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return dup;
    }

    // 7. (브랜드 + 모델코드 + 사이즈 + 색상) 조합 중복 검사
    public boolean isDuplicateSpec(String brand, String model_code, double shoe_size, String color, Long exclude_product_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean dup = false;

        String sql = "select count(*) from products where brand=? and model_code=? and shoe_size=? and color=?"
                   + (exclude_product_id != null ? " and product_id <> ?" : "");

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, brand);
            pstmt.setString(2, model_code);
            pstmt.setDouble(3, shoe_size);
            pstmt.setString(4, color);
            if (exclude_product_id != null) {
                pstmt.setLong(5, exclude_product_id);
            }
            rs = pstmt.executeQuery();
            if (rs.next()) {
                dup = rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return dup;
    }

    // 8. 거래 이력(발주/입출고) 존재 여부 확인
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

    // 9. 상품 비활성화
    public int deactivateProduct(long product_id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int result = 0;

        String sql = "update products set status='N' where product_id=? and status='Y'";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, product_id);
            result = pstmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(null, pstmt, conn);
        }
        return result;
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