package inventory.dao;

import java.sql.*;
import common.DBConnection;
import inventory.bean.StockIOBean;

public class StockIODAO {

    private static final StockIODAO instance = new StockIODAO();

    private StockIODAO() {
    }

    public static StockIODAO getInstance() {
        return instance;
    }

    // 입고 대상 조회

    // 입고 검수

    // 중복 입고 검사

    // 입고 확정

    // 출고 등록 및 확정
    public int confirmOutbound(Connection conn, StockIOBean bean) throws SQLException {
        if (conn == null || bean == null || bean.getStorage_id() <= 0
                || bean.getProduct_id() <= 0 || bean.getQuantity() <= 0) {
            return 0;
        }
        PreparedStatement pstmtInven = null;
        PreparedStatement pstmtIo = null;

        // 보유 재고가 충분할 때만 조건부 차감 (동시 출고 시 음수 재고 차단)
        String sqlInven = "update inventory "
                        + "set quantity = quantity - ?, updated_at = sysdate "
                        + "where storage_id = ? and product_id = ? and quantity >= ?";

        // 확정된 출고 기록 추가 (출고이므로 po_id는 null)
        String sqlIo = "insert into stock_io ("
                     + "io_id, storage_id, product_id, po_id, user_id, "
                     + "io_type, quantity, destination, reason, created_at"
                     + ") values ("
                     + "stock_io_seq.nextval, ?, ?, null, ?, "
                     + "'OUT', ?, ?, ?, sysdate)";
        try {
            pstmtInven = conn.prepareStatement(sqlInven);
            pstmtInven.setLong(1, bean.getQuantity());
            pstmtInven.setLong(2, bean.getStorage_id());
            pstmtInven.setLong(3, bean.getProduct_id());
            pstmtInven.setLong(4, bean.getQuantity());

            int updated = pstmtInven.executeUpdate();
            if (updated != 1) {
                return -1;
            }

            pstmtIo = conn.prepareStatement(sqlIo);
            pstmtIo.setLong(1, bean.getStorage_id());
            pstmtIo.setLong(2, bean.getProduct_id());
            pstmtIo.setString(3, bean.getUser_id());
            pstmtIo.setLong(4, bean.getQuantity());
            pstmtIo.setString(5, bean.getDestination());
            pstmtIo.setString(6, bean.getReason());

            return pstmtIo.executeUpdate();
        } finally {
            if (pstmtInven != null) pstmtInven.close();
            if (pstmtIo != null) pstmtIo.close();
        }
    } // confirmOutbound

    // 입출고 이력 조회

    // 기간별 입출고 이력 검색

    // 입출고 통계 조회

}