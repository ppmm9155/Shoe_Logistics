package user.dao;

import java.sql.*;
import common.DBConnection;
import user.bean.StorageManagerBean;

public class StorageManagerDAO {

    private static final StorageManagerDAO instance = new StorageManagerDAO();

    private StorageManagerDAO() {
    }

    public static StorageManagerDAO getInstance() {
        return instance;
    }

    // 담당 창고 조회

    // 창고 담당자 등록

    // 담당 창고 변경

    // 담당 창고 해제

}