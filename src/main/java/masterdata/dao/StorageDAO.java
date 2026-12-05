package masterdata.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import common.DBConnection;
import masterdata.bean.StorageBean;

public class StorageDAO {

    private static StorageDAO dao;

    private StorageDAO() {
    }

    public static StorageDAO getInstance() {
        if (dao == null) {
            dao = new StorageDAO();
        }
        return dao;
    }

    // 창고 상세 조회
    public StorageBean getStorage(long storage_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        StorageBean sb = null;

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "select storage_id, storage_name, address, "
                       + "phone, status "
                       + "from storage where storage_id=?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, storage_id);

            rs = pstmt.executeQuery();

            if(rs.next()) {

                sb = new StorageBean();

                sb.setStorage_id(rs.getLong("storage_id"));
                sb.setStorage_name(rs.getString("storage_name"));
                sb.setAddress(rs.getString("address"));
                sb.setPhone(rs.getString("phone"));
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

    // 운영 중인 창고 목록 조회


	// 창고 비활성화
	 public ArrayList<StorageBean> getActiveStorageList() {

	        Connection conn = null;
	        PreparedStatement pstmt = null;
	        ResultSet rs = null;

        ArrayList<StorageBean> list =
            new ArrayList<StorageBean>();

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "select storage_id, storage_name "
                       + "from storage "
                       + "where status='Y' "
                       + "order by storage_name";

            pstmt = conn.prepareStatement(sql);

            rs = pstmt.executeQuery();

            while(rs.next()) {

                StorageBean sb = new StorageBean();

                sb.setStorage_id(rs.getLong("storage_id"));
                sb.setStorage_name(rs.getString("storage_name"));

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
