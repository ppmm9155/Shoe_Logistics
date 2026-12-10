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

    public SupplierBean makeSupplierBean(ResultSet rs) throws SQLException {

        SupplierBean sb = new SupplierBean();

        sb.setSupply_id(rs.getLong("supply_id"));
        sb.setSupply_name(rs.getString("supply_name"));
        sb.setAddress(rs.getString("address"));
        sb.setPhone(rs.getString("phone"));
        sb.setEmail(rs.getString("email"));
        sb.setContract_start_at(rs.getTimestamp("contract_start_at"));
        sb.setContract_end_at(rs.getTimestamp("contract_end_at"));
        sb.setStatus(rs.getString("status"));

        return sb;
    }

    // 전체 공급업체 목록 조회
    public ArrayList<SupplierBean> getAllSupplier() {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<SupplierBean> lists = new ArrayList<SupplierBean>();

        String sql = "select * from suppliers";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                SupplierBean sb = makeSupplierBean(rs);
                lists.add(sb);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            try {
                if (pstmt != null) pstmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            try {
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return lists;
    }

    // 팀원 코드의 검색 메서드 유지
    public ArrayList<SupplierBean> searchSupplier(
            String keyword, String status) {

        return getSupplierList(keyword, status);
    }

    // 공급업체 번호, 업체명 및 계약 상태 검색
    public ArrayList<SupplierBean> getSupplierList(
            String keyword, String contractStatus) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<SupplierBean> lists = new ArrayList<SupplierBean>();

        StringBuilder sql = new StringBuilder(
            "select supply_id, supply_name, address, phone, "
          + "email, contract_start_at, contract_end_at, status "
          + "from suppliers where 1=1 "
        );

        if (keyword != null && !keyword.trim().equals("")) {
            sql.append(
                "and (to_char(supply_id) like ? "
              + "or upper(supply_name) like upper(?)) "
            );
        }

        if ("ACTIVE".equals(contractStatus) ||
            "TERMINATED".equals(contractStatus)) {
            sql.append("and status = ? ");
        }

        sql.append("order by supply_id desc");

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;

            if (keyword != null && !keyword.trim().equals("")) {
                pstmt.setString(idx++, "%" + keyword.trim() + "%");
                pstmt.setString(idx++, "%" + keyword.trim() + "%");
            }

            if ("ACTIVE".equals(contractStatus) ||
                "TERMINATED".equals(contractStatus)) {
                pstmt.setString(idx++, contractStatus);
            }

            rs = pstmt.executeQuery();

            while (rs.next()) {
                SupplierBean sb = makeSupplierBean(rs);
                lists.add(sb);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            try {
                if (pstmt != null) pstmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            try {
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return lists;
    }

    // 공급업체 등록
    public int insertSupplier(SupplierBean sb) {

        Connection conn = null;
        PreparedStatement pstmt = null;

        int cnt = -1;

        String sql = "insert into suppliers values("
                   + "suppliers_seq.nextval,?,?,?,?,?,?,'ACTIVE')";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, sb.getSupply_name());
            pstmt.setString(2, sb.getAddress());
            pstmt.setString(3, sb.getPhone());
            pstmt.setString(4, sb.getEmail());
            pstmt.setTimestamp(5, sb.getContract_start_at());
            pstmt.setTimestamp(6, sb.getContract_end_at());

            cnt = pstmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (pstmt != null) pstmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            try {
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return cnt;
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

            if (rs.next()) {
                sb = makeSupplierBean(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            try {
                if (pstmt != null) pstmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            try {
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return sb;
    }

    // 공급업체 정보 수정
    public int updateSupplier(SupplierBean sb) {

        Connection conn = null;
        PreparedStatement pstmt = null;

        int cnt = -1;

        String sql = "UPDATE suppliers SET "
                   + "supply_name=?, address=?, phone=?, email=?, "
                   + "contract_start_at=?, contract_end_at=? "
                   + "WHERE supply_id=?";
        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, sb.getSupply_name());
            pstmt.setString(2, sb.getAddress());
            pstmt.setString(3, sb.getPhone());
            pstmt.setString(4, sb.getEmail());
            pstmt.setTimestamp(5, sb.getContract_start_at());
            pstmt.setTimestamp(6, sb.getContract_end_at());
            pstmt.setLong(7, sb.getSupply_id());

            cnt = pstmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (pstmt != null) pstmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            try {
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return cnt;
    }

    // 공급업체 계약 종료
    public int terminateSupplier(long supply_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;

        int cnt = -1;

        String sql = "update suppliers "
                   + "set status='TERMINATED' where supply_id=?";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, supply_id);

            cnt = pstmt.executeUpdate();

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (pstmt != null) pstmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            try {
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return cnt;
    }

    // 공급업체 계약 활성화
    public int activeSupplier(long supply_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;

        int cnt = -1;

        String sql = "update suppliers "
                   + "set status='ACTIVE' where supply_id=?";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, supply_id);

            cnt = pstmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (pstmt != null) pstmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            try {
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return cnt;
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

            while (rs.next()) {

                SupplierBean sb = new SupplierBean();

                sb.setSupply_id(rs.getLong("supply_id"));
                sb.setSupply_name(rs.getString("supply_name"));

                list.add(sb);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            try {
                if (pstmt != null) pstmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            try {
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return list;
    }
}