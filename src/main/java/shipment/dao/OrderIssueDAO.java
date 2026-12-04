package shipment.dao;

import java.sql.*;
import common.DBConnection;
import shipment.bean.OrderIssueBean;

public class OrderIssueDAO {

    private static final OrderIssueDAO instance = new OrderIssueDAO();

    private OrderIssueDAO() {
    }

    public static OrderIssueDAO getInstance() {
        return instance;
    }

    // 업무 문제 등록

    // 업무 문제 목록 조회

    // 업무 문제 상세 조회

    // 중복 업무 문제 검사

    // 업무 문제 상태 변경

    // 업무 문제 해결 처리

    // 납품 지연 확인

}