package masterdata.dao;

import java.sql.*;
import common.DBConnection;
import masterdata.bean.StorageBean;

public class StorageDAO {

    private static final StorageDAO instance = new StorageDAO();

    private StorageDAO() {
    }

    public static StorageDAO getInstance() {
        return instance;
    }

    // 창고 등록

    // 창고 목록 조회

    // 창고 상세 조회

    // 창고 정보 수정

    // 창고 검색

    // 창고 비활성화

}