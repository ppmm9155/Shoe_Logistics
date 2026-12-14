package masterdata.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import common.DBConnection;
import masterdata.bean.SupplierBean;
import user.dao.ActivityLogDAO;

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
        }finally{
            try {
            	if(rs!= null) {
            		rs.close();
            	}
            	if(pstmt != null){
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
        }finally{
            try {
            	if(rs!= null) {
            		rs.close();
            	}
            	if(pstmt != null){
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
    }
    
 // 계약 종료일이 지난 공급업체 자동 종료 및 미완료 발주 확인
    public int syncExpiredSuppliers(String admin_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        boolean oldAutoCommit = true;
        int cnt = 0;

        ArrayList<Long> supplyIds = new ArrayList<Long>();
        ArrayList<String> supplyNames = new ArrayList<String>();

        try {
            conn = DBConnection.getInstance().getConnection();

            oldAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);

            String sql = "select supply_id, supply_name "
                       + "from suppliers "
                       + "where status='ACTIVE' "
                       + "and contract_end_at is not null "
                       + "and trunc(contract_end_at) < trunc(sysdate) "
                       + "for update";

            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                supplyIds.add(rs.getLong("supply_id"));
                supplyNames.add(rs.getString("supply_name"));
            }

            rs.close();
            rs = null;
            pstmt.close();
            pstmt = null;

            for (int i = 0; i < supplyIds.size(); i++) {

                // 미완료 발주 건수 확인
                sql = "select count(*) from purchase_orders "
                    + "where supply_id=? "
                    + "and order_status in "
                    + "('REQUESTED', 'APPROVED', 'PREPARING', 'SHIPPED')";

                pstmt = conn.prepareStatement(sql);
                pstmt.setLong(1, supplyIds.get(i));

                rs = pstmt.executeQuery();

                int pendingCount = 0;

                if (rs.next()) {
                    pendingCount = rs.getInt(1);
                }

                rs.close();
                rs = null;
                pstmt.close();
                pstmt = null;

                // 계약 종료 상태 변경
                sql = "update suppliers "
                    + "set status='TERMINATED' "
                    + "where supply_id=? and status='ACTIVE' "
                    + "and contract_end_at is not null "
                    + "and trunc(contract_end_at) < trunc(sysdate)";

                pstmt = conn.prepareStatement(sql);
                pstmt.setLong(1, supplyIds.get(i));

                int updateCnt = pstmt.executeUpdate();

                pstmt.close();
                pstmt = null;

                if (updateCnt == 1) {
                    String description =
                        supplyNames.get(i) + " 계약 기간 만료로 자동 종료";
                    if (pendingCount > 0) {
                        description +=
                            " (미완료 발주 " + pendingCount + "건 확인 필요)";
                    } else {
                        description += " (미완료 발주 없음)";
                    }
                    int logCnt =
                        ActivityLogDAO.getInstance().insertActivityLog(
                            conn,
                            admin_id,
                            "SUPPLIER_AUTO_TERMINATE",
                            "SUPPLIER",
                            String.valueOf(supplyIds.get(i)),
                            description
                        );
                    if (logCnt != 1) {
                        throw new SQLException("자동 종료 활동 로그 등록 실패");
                    }
                    cnt++;
                }
            }
            conn.commit();
            return cnt;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            return -1;
        }finally{
            try {
            	if(rs!= null) {
            		rs.close();
            	}
            	if(pstmt != null){
            		pstmt.close();
            	}
            	if(conn != null) {
            		conn.setAutoCommit(oldAutoCommit);
            		conn.close();
            	}
            }catch(SQLException e) {
            	e.printStackTrace();
            }
        }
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
        }finally{
            try {
            	if(pstmt != null){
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
        }finally{
            try {
            	if(rs!= null) {
            		rs.close();
            	}
            	if(pstmt != null){
            		pstmt.close();
            	}
            	if(conn != null) {
            		conn.close();
            	}
            }catch(SQLException e) {
            	e.printStackTrace();
            }
        }
        return sb;
    }

 // 공급업체 정보 수정 및 계약 기간 변경 이력 저장
    public int updateSupplier(SupplierBean sb, String admin_id) {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        boolean oldAutoCommit = true;

        try {
            conn = DBConnection.getInstance().getConnection();

            oldAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);

            // 기존 계약 정보 조회 및 잠금
            String sql = "select supply_name, contract_start_at, contract_end_at "
                       + "from suppliers where supply_id=? for update";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, sb.getSupply_id());

            rs = pstmt.executeQuery();

            if (!rs.next()) {
                conn.rollback();
                return 0;
            }

            String oldName = rs.getString("supply_name");

            java.sql.Timestamp oldStartAt =
                rs.getTimestamp("contract_start_at");

            java.sql.Timestamp oldEndAt =
                rs.getTimestamp("contract_end_at");

            rs.close();
            rs = null;

            pstmt.close();
            pstmt = null;

            // 변경 전 날짜와 변경 후 날짜 비교
            String oldStart = oldStartAt == null
                    ? "미등록"
                    : oldStartAt.toLocalDateTime().toLocalDate().toString();

            String oldEnd = oldEndAt == null
                    ? "미정"
                    : oldEndAt.toLocalDateTime().toLocalDate().toString();

            String newStart = sb.getContract_start_at() == null
                    ? "미등록"
                    : sb.getContract_start_at()
                        .toLocalDateTime().toLocalDate().toString();

            String newEnd = sb.getContract_end_at() == null
                    ? "미정"
                    : sb.getContract_end_at()
                        .toLocalDateTime().toLocalDate().toString();

            boolean contractChanged =
                    !oldStart.equals(newStart)
                    || !oldEnd.equals(newEnd);

            // 공급업체 정보 수정
            sql = "UPDATE suppliers SET "
                + "supply_name=?, address=?, phone=?, email=?, "
                + "contract_start_at=?, contract_end_at=? "
                + "WHERE supply_id=?";

            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, sb.getSupply_name());
            pstmt.setString(2, sb.getAddress());
            pstmt.setString(3, sb.getPhone());
            pstmt.setString(4, sb.getEmail());
            pstmt.setTimestamp(5, sb.getContract_start_at());
            pstmt.setTimestamp(6, sb.getContract_end_at());
            pstmt.setLong(7, sb.getSupply_id());

            int cnt = pstmt.executeUpdate();

            pstmt.close();
            pstmt = null;

            if (cnt != 1) {
                conn.rollback();
                return 0;
            }
            // 계약 기간이 변경된 경우에만 활동 로그 등록
            if (contractChanged) {
                String description =
                    oldName + " 계약 기간 변경: "
                    + "시작일 " + oldStart + " → " + newStart
                    + ", 종료일 " + oldEnd + " → " + newEnd;

                int logCnt =
                    ActivityLogDAO.getInstance().insertActivityLog(
                        conn,
                        admin_id,
                        "SUPPLIER_CONTRACT_UPDATE",
                        "SUPPLIER",
                        String.valueOf(sb.getSupply_id()),
                        description
                    );
                if (logCnt != 1) {
                    throw new SQLException("계약 기간 변경 로그 등록 실패");
                }
            }

            conn.commit();

            return cnt;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }

            return -1;

        }finally{
            try {
            	if(rs!= null) {
            		rs.close();
            	}
            	if(pstmt != null){
            		pstmt.close();
            	}
            	if(conn != null) {
            		conn.setAutoCommit(oldAutoCommit);
            		conn.close();
            	}
            }catch(SQLException e) {
            	e.printStackTrace();
            }
        }
    }

 // 공급업체 계약 종료 및 미완료 발주 검사, 활동 로그 등록
 // 반환값: 1 성공, 0 업체 없음 또는 이미 종료, -2 미완료 발주 존재, -1 DB 오류
 public int terminateSupplier(long supply_id, String admin_id) {

     Connection conn = null;
     PreparedStatement pstmt = null;
     ResultSet rs = null;

     boolean oldAutoCommit = true;
     String supplierName = "";

     try {
         conn = DBConnection.getInstance().getConnection();

         oldAutoCommit = conn.getAutoCommit();
         conn.setAutoCommit(false);

         // 공급업체 정보 확인 및 잠금
         String sql = "select supply_name, status "
                    + "from suppliers "
                    + "where supply_id=? "
                    + "for update";

         pstmt = conn.prepareStatement(sql);
         pstmt.setLong(1, supply_id);

         rs = pstmt.executeQuery();

         if (!rs.next()) {
             conn.rollback();
             return 0;
         }
         supplierName = rs.getString("supply_name");
         String status = rs.getString("status");

         rs.close();
         rs = null;
         pstmt.close();
         pstmt = null;

         if (!"ACTIVE".equals(status)) {
             conn.rollback();
             return 0;
         }
         // 미완료 발주 건수 확인
         sql = "select count(*) "
             + "from purchase_orders "
             + "where supply_id=? "
             + "and order_status in "
             + "('REQUESTED', 'APPROVED', 'PREPARING', 'SHIPPED')";

         pstmt = conn.prepareStatement(sql);
         pstmt.setLong(1, supply_id);

         rs = pstmt.executeQuery();

         int pendingCount = 0;

         if (rs.next()) {
             pendingCount = rs.getInt(1);
         }
         rs.close();
         rs = null;
         pstmt.close();
         pstmt = null;
         // 미완료 발주가 있으면 계약 종료 차단
         if (pendingCount > 0) {
             conn.rollback();
             return -2;
         }
         // 공급업체 계약 종료
         sql = "update suppliers "
             + "set status='TERMINATED' "
             + "where supply_id=? and status='ACTIVE'";

         pstmt = conn.prepareStatement(sql);
         pstmt.setLong(1, supply_id);

         int cnt = pstmt.executeUpdate();

         pstmt.close();
         pstmt = null;

         if (cnt != 1) {
             conn.rollback();
             return 0;
         }
         // 계약 종료 활동 로그 등록
         int logCnt =
             ActivityLogDAO.getInstance().insertActivityLog(
                 conn,
                 admin_id,
                 "SUPPLIER_TERMINATE",
                 "SUPPLIER",
                 String.valueOf(supply_id),
                 supplierName + " 계약 수동 종료"
             );
         if (logCnt != 1) {
             throw new SQLException("공급업체 계약 종료 로그 등록 실패");
         }

         conn.commit();

         return 1;
         
     } catch (SQLException e) {
         e.printStackTrace();
         if (conn != null) {
             try {
                 conn.rollback();
             } catch (SQLException ex) {
                 ex.printStackTrace();
             }
         }
         return -1;
         
     }finally{
         try {
         	if(rs!= null) {
         		rs.close();
         	}
         	if(pstmt != null){
         		pstmt.close();
         	}
         	if(conn != null) {
         		conn.setAutoCommit(oldAutoCommit);
         		conn.close();
         	}
         }catch(SQLException e) {
         	e.printStackTrace();
         }
     }
 }

    // 공급업체 계약 활성화
 // 공급업체 계약 활성화 및 활동 로그 등록
 // 반환값: 1 성공, 0 업체 없음 또는 이미 활성화, -2 계약 기간 오류, -1 DB 오류
 public int activeSupplier(long supply_id, String admin_id) {

     Connection conn = null;
     PreparedStatement pstmt = null;
     ResultSet rs = null;

     int cnt = -1;
     String supplierName = "";
     String contractValid = "N";
     try {
         conn = DBConnection.getInstance().getConnection();
         conn.setAutoCommit(false);

         // 업체 정보 및 계약 기간 확인
         String sql = "select supply_name, "
                    + "case when trunc(sysdate) < trunc(contract_start_at) "
                    + "or (contract_end_at is not null "
                    + "and trunc(sysdate) > trunc(contract_end_at)) "
                    + "then 'N' else 'Y' end as contract_valid "
                    + "from suppliers "
                    + "where supply_id=? and status='TERMINATED' "
                    + "for update";

         pstmt = conn.prepareStatement(sql);
         pstmt.setLong(1, supply_id);

         rs = pstmt.executeQuery();

         if (!rs.next()) {
             conn.rollback();
             return 0;
         }
         supplierName = rs.getString("supply_name");
         contractValid = rs.getString("contract_valid");

         rs.close();
         rs = null;

         pstmt.close();
         pstmt = null;

         // 현재 계약 기간이 유효한지 확인
         if (!"Y".equals(contractValid)) {
             conn.rollback();
             return -2;
         }

         // 공급업체 계약 활성화
         sql = "update suppliers "
             + "set status='ACTIVE' "
             + "where supply_id=? and status='TERMINATED'";

         pstmt = conn.prepareStatement(sql);
         pstmt.setLong(1, supply_id);

         cnt = pstmt.executeUpdate();

         pstmt.close();
         pstmt = null;

         if (cnt != 1) {
             conn.rollback();
             return 0;
         }
         // 활동 로그 등록
         int logCnt = ActivityLogDAO.getInstance().insertActivityLog(
             conn,
             admin_id,
             "SUPPLIER_ACTIVATE",
             "SUPPLIER",
             String.valueOf(supply_id),
             supplierName + " 계약 재활성화"
         );
         if (logCnt != 1) {
             conn.rollback();
             return -1;
         }
         // 모든 작업 성공 시 DB 반영
         conn.commit();
         return 1;
     } catch (SQLException e) {
         e.printStackTrace();
         if (conn != null) {
             try {
                 conn.rollback();
             } catch (SQLException ex) {
                 ex.printStackTrace();
             }
         }
         return -1;
     }finally{
         try {
         	if(rs!= null) {
         		rs.close();
         	}
         	if(pstmt != null){
         		pstmt.close();
         	}
         	if(conn != null) {
         		conn.setAutoCommit(true);
         		conn.close();
         	}
         }catch(SQLException e) {
         	e.printStackTrace();
         }
     }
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
        }finally{
            try {
            	if(rs!= null) {
            		rs.close();
            	}
            	if(pstmt != null){
            		pstmt.close();
            	}
            	if(conn != null) {
            		conn.close();
            	}
            }catch(SQLException e) {
            	e.printStackTrace();
            }
        }
        return list;
    }
    
 // 공급업체 검색 결과 전체 건수 조회
    public int getSupplierCount(String keyword, String contractStatus){

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        int count = -1;

        String sql = "select count(*) as cnt "
                   + "from suppliers where 1=1 ";

        if(keyword != null && !keyword.trim().equals("")){
            sql += "and (to_char(supply_id) like ? "
                 + "or upper(supply_name) like upper(?)) ";
        }

        if("ACTIVE".equals(contractStatus) ||
           "TERMINATED".equals(contractStatus)){

            sql += "and status = ? ";
        }

        try{
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);

            int idx = 1;

            if(keyword != null && !keyword.trim().equals("")){
                pstmt.setString(idx++, "%" + keyword.trim() + "%");
                pstmt.setString(idx++, "%" + keyword.trim() + "%");
            }

            if("ACTIVE".equals(contractStatus) ||
               "TERMINATED".equals(contractStatus)){

                pstmt.setString(idx++, contractStatus);
            }

            rs = pstmt.executeQuery();

            if(rs.next()){
                count = rs.getInt("cnt");
            }

        }catch(SQLException e){
            e.printStackTrace();

        }finally{
            try {
            	if(rs!= null) {
            		rs.close();
            	}
            	if(pstmt != null){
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

    }//getSupplierCount
    
 // 공급업체 목록 페이지별 조회
    public ArrayList<SupplierBean> getSupplierList(
            String keyword, String contractStatus,
            int startRow, int endRow){

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ArrayList<SupplierBean> lists =
            new ArrayList<SupplierBean>();

        String sql = "select supply_id, supply_name, address, phone, "
                   + "email, contract_start_at, contract_end_at, status "
                   + "from suppliers where 1=1 ";

        if(keyword != null && !keyword.trim().equals("")){
            sql += "and (to_char(supply_id) like ? "
                 + "or upper(supply_name) like upper(?)) ";
        }

        if("ACTIVE".equals(contractStatus) ||
           "TERMINATED".equals(contractStatus)){

            sql += "and status = ? ";
        }

        sql += "order by supply_id desc";

        // 페이지별 조회
        sql = "select * from "
            + "(select rownum as rank, t.* from (" + sql + ") t) "
            + "where rank between ? and ? order by rank";

        try{
            conn = DBConnection.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);

            int idx = 1;

            if(keyword != null && !keyword.trim().equals("")){
                pstmt.setString(idx++, "%" + keyword.trim() + "%");
                pstmt.setString(idx++, "%" + keyword.trim() + "%");
            }

            if("ACTIVE".equals(contractStatus) ||
               "TERMINATED".equals(contractStatus)){

                pstmt.setString(idx++, contractStatus);
            }

            pstmt.setInt(idx++, startRow);
            pstmt.setInt(idx, endRow);

            rs = pstmt.executeQuery();

            while(rs.next()){
                SupplierBean sb = makeSupplierBean(rs);
                lists.add(sb);
            }

        }catch(SQLException e){
            e.printStackTrace();
            return null;

        }finally{
            try {
            	if(rs!= null) {
            		rs.close();
            	}
            	if(pstmt != null){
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

    }//getSupplierList
}