package shipment.dao;

import java.sql.*;
import common.DBConnection;
import shipment.bean.ShipmentBean;

public class ShipmentDAO {

    private static final ShipmentDAO instance = new ShipmentDAO();

    private ShipmentDAO() {
    }

    public static ShipmentDAO getInstance() {
        return instance;
    }

    // 배송 등록

    // 배송 목록 조회

    // 배송 상세 조회

    // 발송 처리

    // 수동 배송 상태 변경

    // 배송 취소

    // 재배송 등록

    // 재배송 이력 조회

}