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

    // 본인 알림 목록 조회

    // 읽지 않은 알림 개수 조회

    // 알림 읽음 처리

    // 중복 알림 검사

}