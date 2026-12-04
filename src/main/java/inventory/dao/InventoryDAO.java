package inventory.dao;

import java.sql.*;
import common.DBConnection;
import inventory.bean.InventoryBean;

public class InventoryDAO {

    private static final InventoryDAO instance = new InventoryDAO();

    private InventoryDAO() {
    }

    public static InventoryDAO getInstance() {
        return instance;
    }

    // 초기 재고 행 생성

    // 전체 재고 조회

    // 창고별 재고 조회

    // 상품별 재고 상세 조회

    // 부족 재고 조회

    // 안전 재고 기준 변경

    // 입고에 따른 재고 증가

    // 출고에 따른 재고 감소

    // 출고 가능 수량 검사

}