package shipment.dao;

import java.sql.*;
import common.DBConnection;
import shipment.bean.NotificationBean;

public class NotificationDAO {

    private static final NotificationDAO instance = new NotificationDAO();

    private NotificationDAO() {
    }

    public static NotificationDAO getInstance() {
        return instance;
    }

    // 알림 생성
    public int insertIssueNotifications(Connection conn,
            long issue_id, String message) throws SQLException {

        PreparedStatement pstmt = null;

        int cnt = -1;

        String sql = "insert into notifications ("
                   + "notification_id, user_id, issue_id, "
                   + "message, is_read, created_at) "
                   + "select notifications_seq.nextval, "
                   + "u.user_id, oi.issue_id, ?, 'N', sysdate "
                   + "from users u "
                   + "join order_issues oi on oi.issue_id = ? "
                   + "join purchase_orders po on oi.po_id = po.po_id "
                   + "where u.status = 'Y' "
                   + "and (u.permission = 1 "
                   + "or (u.permission = 2 and exists ("
                   + "select 1 from supply_manager sm "
                   + "where sm.user_id = u.user_id "
                   + "and sm.supply_id = po.supply_id)) "
                   + "or (u.permission = 3 and exists ("
                   + "select 1 from storage_manager stm "
                   + "where stm.user_id = u.user_id "
                   + "and stm.storage_id = po.storage_id))) "
                   + "and not exists ("
                   + "select 1 from notifications n "
                   + "where n.user_id = u.user_id "
                   + "and n.issue_id = oi.issue_id)";

        try {
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, message);
            pstmt.setLong(2, issue_id);

            cnt = pstmt.executeUpdate();

        } finally {
            if(pstmt != null) {
                pstmt.close();
            }
        }

        return cnt;

    }//insertIssueNotifications

    // 본인 알림 목록 조회

    // 읽지 않은 알림 개수 조회

    // 알림 읽음 처리

    // 중복 알림 검사

}