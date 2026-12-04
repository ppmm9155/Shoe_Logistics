package user.dao;

import java.sql.*;
import common.DBConnection;
import user.bean.SupplyManagerBean;

public class SupplyManagerDAO {

    private static final SupplyManagerDAO instance = new SupplyManagerDAO();

    private SupplyManagerDAO() {
    }

    public static SupplyManagerDAO getInstance() {
        return instance;
    }

    // 공급업체 소속 조회

    // 공급업체 담당자 등록

    // 공급업체 소속 변경

    // 공급업체 소속 해제

}