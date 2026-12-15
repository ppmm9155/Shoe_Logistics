package masterdata.dao;

import java.sql.*;
import java.util.ArrayList;
import common.DBConnection;
import masterdata.bean.StorageBean;

public class StorageDAO {

    private static final StorageDAO instance = new StorageDAO();

    private StorageDAO() {
    }

    public static StorageDAO getInstance() {
        return instance;
    }

    // 창고 등록
    public int insertStorage(StorageBean bean) {

        int cnt = -1;

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "insert into storage "
                       + "(storage_id, storage_name, address, phone) "
                       + "values (storage_seq.nextval, ?, ?, ?)";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, bean.getStorage_name());
            pstmt.setString(2, bean.getAddress());
            pstmt.setString(3, bean.getPhone());

            cnt = pstmt.executeUpdate();

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return cnt;
    }

    // 창고 목록 조회
    public ArrayList<StorageBean> selectStorageDAO() {

        ArrayList<StorageBean> lists = new ArrayList<StorageBean>();

        String sql = "select * from storage order by storage_id";

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {

                StorageBean sbean = new StorageBean();

                sbean.setStorage_id(rs.getInt("storage_id"));
                sbean.setStorage_name(rs.getString("storage_name"));
                sbean.setAddress(rs.getString("address"));
                sbean.setPhone(rs.getString("phone"));
                sbean.setStatus(rs.getString("status"));

                lists.add(sbean);
            }
        } catch (SQLException e) {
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
        return lists;
    }

    // 창고명 및 운영 상태 검색
    public ArrayList<StorageBean> searchStorageDAO(
            String keyword, String storageStatus) {

        ArrayList<StorageBean> lists = new ArrayList<StorageBean>();

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        StringBuilder sql = new StringBuilder(
            "select storage_id, storage_name, address, phone, status "
          + "from storage where 1=1 "
        );

        if (keyword != null && !keyword.trim().equals("")) {
            sql.append("and storage_name like ? ");
        }

        if ("Y".equals(storageStatus) || "N".equals(storageStatus)) {
            sql.append("and status = ? ");
        }

        sql.append("order by storage_id");

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;

            if (keyword != null && !keyword.trim().equals("")) {
                pstmt.setString(idx++, "%" + keyword.trim() + "%");
            }

            if ("Y".equals(storageStatus) || "N".equals(storageStatus)) {
                pstmt.setString(idx++, storageStatus);
            }

            rs = pstmt.executeQuery();

            while (rs.next()) {

                StorageBean sbean = new StorageBean();

                sbean.setStorage_id(rs.getLong("storage_id"));
                sbean.setStorage_name(rs.getString("storage_name"));
                sbean.setAddress(rs.getString("address"));
                sbean.setPhone(rs.getString("phone"));
                sbean.setStatus(rs.getString("status"));

                lists.add(sbean);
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

    // 창고 정보 수정
    public int updateStorage(StorageBean bean) {

        int cnt = -1;

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "update storage set "
                       + "storage_name=?, address=?, phone=? "
                       + "where storage_id=? and status='Y'";

            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, bean.getStorage_name());
            pstmt.setString(2, bean.getAddress());
            pstmt.setString(3, bean.getPhone());
            pstmt.setLong(4, bean.getStorage_id());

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

    // 창고 비활성화
    public int deactivateStorage(long storage_id) {

        // 성공 1, 대상 없음 또는 이미 비활성화 0, 실패 -1
        int cnt = -1;

        Connection conn = null;
        PreparedStatement pstmt = null;

        if (storage_id <= 0) {
            return -1;
        }
        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "update storage "
                       + "set status='N' "
                       + "where storage_id=? and status='Y'";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, storage_id);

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


	// 창고 운영 재개
	public int activateStorage(long storage_id, String user_id){

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		int cnt = -1;

		if(storage_id <= 0 || user_id == null || user_id.trim().equals("")){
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

			// 운영 중지된 창고만 운영 재개
			sql = "update storage set status='Y' "
					+ "where storage_id=? and status='N' "
					+ "and exists (select 1 from users "
					+ "where user_id=? and status='Y' and permission=1)";

			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, storage_id);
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

	}//activateStorage

    // 창고 번호, 창고명 및 운영 상태 검색
    public ArrayList<StorageBean> searchStorage(
            String keyword, String status) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<StorageBean> lists = new ArrayList<StorageBean>();

        StringBuilder sql = new StringBuilder(
            "select * from storage where 1=1 "
        );

        if (keyword != null && !keyword.trim().equals("")) {
            sql.append(
                "and (to_char(storage_id) like ? "
              + "or upper(storage_name) like upper(?)) "
            );
        }

        if ("Y".equals(status) || "N".equals(status)) {
            sql.append("and status = ? ");
        }

        sql.append("order by storage_id");

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;

            if (keyword != null && !keyword.trim().equals("")) {
                pstmt.setString(idx++, "%" + keyword.trim() + "%");
                pstmt.setString(idx++, "%" + keyword.trim() + "%");
            }

            if ("Y".equals(status) || "N".equals(status)) {
                pstmt.setString(idx++, status);
            }

            rs = pstmt.executeQuery();

            while (rs.next()) {

                StorageBean bean = new StorageBean();

                bean.setStorage_id(rs.getLong("storage_id"));
                bean.setStorage_name(rs.getString("storage_name"));
                bean.setAddress(rs.getString("address"));
                bean.setPhone(rs.getString("phone"));
                bean.setStatus(rs.getString("status"));

                lists.add(bean);
            }
        } catch (SQLException e) {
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
        return lists;
    }

    // 창고 상세와 사용자 소속 창고 조회에 공통 사용
    public StorageBean getStorage(long storage_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        StorageBean storage = null;

        String sql = "select storage_id, storage_name, address, phone, status "
                   + "from storage where storage_id=?";

        try {
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, storage_id);
            rs = pstmt.executeQuery();

            if (rs.next()) {

                storage = new StorageBean();

                storage.setStorage_id(rs.getLong("storage_id"));
                storage.setStorage_name(rs.getString("storage_name"));
                storage.setAddress(rs.getString("address"));
                storage.setPhone(rs.getString("phone"));
                storage.setStatus(rs.getString("status"));
            }
        } catch (SQLException e) {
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
        return storage;
    }

    // 운영 중인 창고 목록 조회
    public ArrayList<StorageBean> getActiveStorageList() {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<StorageBean> list = new ArrayList<StorageBean>();

        try {
            conn = DBConnection.getInstance().getConnection();

            String sql = "select storage_id, storage_name "
                       + "from storage "
                       + "where status='Y' "
                       + "order by storage_name";

            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {

                StorageBean sb = new StorageBean();

                sb.setStorage_id(rs.getLong("storage_id"));
                sb.setStorage_name(rs.getString("storage_name"));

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