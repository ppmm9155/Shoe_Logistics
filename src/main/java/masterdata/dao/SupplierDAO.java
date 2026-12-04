package masterdata.dao;

import java.sql.*;
import common.DBConnection;
import masterdata.bean.SupplierBean;

public class SupplierDAO {

    private static final SupplierDAO instance = new SupplierDAO();

    private SupplierDAO() {
    }

    public static SupplierDAO getInstance() {
        return instance;
    }

    // 공급업체 등록

    // 공급업체 목록 조회

    // 공급업체 상세 조회

    // 공급업체 정보 수정

    // 공급업체 검색

    // 공급업체 계약 종료

}