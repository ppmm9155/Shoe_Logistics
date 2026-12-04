package masterdata.dao;

import java.sql.*;
import common.DBConnection;
import masterdata.bean.ProductBean;

public class ProductDAO {

    private static final ProductDAO instance = new ProductDAO();

    private ProductDAO() {
    }

    public static ProductDAO getInstance() {
        return instance;
    }

    // 상품 등록

    // 상품 목록 조회

    // 상품 상세 조회

    // 상품 정보 수정

    // 상품 검색

    // SKU 중복 검사

    // 상품 비활성화

}