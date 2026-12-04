package user.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import common.DBConnection;
import user.bean.SupplyManagerBean;

public class SupplyManagerDAO {

    private static SupplyManagerDAO dao;

    private SupplyManagerDAO() {
    }

    public static SupplyManagerDAO getInstance() {
        if (dao == null) {
            dao = new SupplyManagerDAO();
        }
        return dao;
    }

    // 공급업체 소속 조회
    public SupplyManagerBean getSupplyManager(String user_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        SupplyManagerBean smb = null;

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "select user_id, supply_id "
                       + "from supply_manager where user_id=?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user_id);

            rs = pstmt.executeQuery();

            if(rs.next()) {

                smb = new SupplyManagerBean();

                smb.setUser_id(rs.getString("user_id"));
                smb.setSupply_id(rs.getLong("supply_id"));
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

        return smb;
    }
}
