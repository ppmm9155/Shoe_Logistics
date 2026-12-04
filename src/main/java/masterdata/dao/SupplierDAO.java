package masterdata.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import common.DBConnection;
import masterdata.bean.SupplierBean;

public class SupplierDAO {

    private static SupplierDAO dao;

    private SupplierDAO() {
    }

    public static SupplierDAO getInstance() {
        if (dao == null) {
            dao = new SupplierDAO();
        }
        return dao;
    }

    // 공급업체 상세 조회
    public SupplierBean getSupplier(long supply_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        SupplierBean sb = null;

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "select supply_id, supply_name, address, phone, "
                       + "email, contract_start_at, contract_end_at, status "
                       + "from suppliers where supply_id=?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, supply_id);

            rs = pstmt.executeQuery();

            if(rs.next()) {

                sb = new SupplierBean();

                sb.setSupply_id(rs.getLong("supply_id"));
                sb.setSupply_name(rs.getString("supply_name"));
                sb.setAddress(rs.getString("address"));
                sb.setPhone(rs.getString("phone"));
                sb.setEmail(rs.getString("email"));
                sb.setContract_start_at(
                    rs.getTimestamp("contract_start_at"));
                sb.setContract_end_at(
                    rs.getTimestamp("contract_end_at"));
                sb.setStatus(rs.getString("status"));
            }

        } catch(SQLException e) {
            e.printStackTrace();

        } finally {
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
                if(conn != null) conn.close();
            } catch(SQLException e) {
                e.printStackTrace();
            }
        }

        return sb;
    }

    // 활성 공급업체 목록 조회
    public ArrayList<SupplierBean> getActiveSupplierList() {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<SupplierBean> list =
            new ArrayList<SupplierBean>();

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "select supply_id, supply_name "
                       + "from suppliers "
                       + "where status='ACTIVE' "
                       + "order by supply_name";

            pstmt = conn.prepareStatement(sql);

            rs = pstmt.executeQuery();

            while(rs.next()) {

                SupplierBean sb = new SupplierBean();

                sb.setSupply_id(rs.getLong("supply_id"));
                sb.setSupply_name(rs.getString("supply_name"));

                list.add(sb);
            }

        } catch(SQLException e) {
            e.printStackTrace();

        } finally {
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
                if(conn != null) conn.close();
            } catch(SQLException e) {
                e.printStackTrace();
            }
        }

        return list;
    }
}
