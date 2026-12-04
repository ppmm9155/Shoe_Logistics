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

    // 입출고 이력 조회

    // 기간별 입출고 이력 검색

    // 입출고 통계 조회

}