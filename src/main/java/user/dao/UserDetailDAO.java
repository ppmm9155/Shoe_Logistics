package user.dao;

import java.sql.*;
import common.DBConnection;
import user.bean.UserDetailBean;

public class UserDetailDAO {

    private static final UserDetailDAO instance = new UserDetailDAO();

    private UserDetailDAO() {
    }

    public static UserDetailDAO getInstance() {
        return instance;
    }

    // 사용자 상세정보 조회

    // 사용자 상세정보 등록

    // 사용자 상세정보 수정

}