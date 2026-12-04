package purchase.dao;

import java.sql.*;
import common.DBConnection;
import purchase.bean.PurchaseOrderBean;

public class PurchaseOrderDAO {

    private static final PurchaseOrderDAO instance = new PurchaseOrderDAO();

    private PurchaseOrderDAO() {
    }

    public static PurchaseOrderDAO getInstance() {
        return instance;
    }

    // 발주 요청

    // 발주 목록 조회

    // 발주 상세 조회

    // 발주 수량 수정

    // 발주 승인

    // 발주 반려

    // 상품 준비 상태 변경

    // 공급 불가 거절

    // 발주 취소

    // 발주 종료

    // 납품 일정 조회

    // 납품 일정 변경

}