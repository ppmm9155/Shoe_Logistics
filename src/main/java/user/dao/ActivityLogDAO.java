package user.dao;

import java.sql.*;
import common.DBConnection;
import user.bean.ActivityLogBean;

public class ActivityLogDAO {

    private static final ActivityLogDAO instance = new ActivityLogDAO();

    private ActivityLogDAO() {
    }

    public static ActivityLogDAO getInstance() {
        return instance;
    }

    // 활동 로그 등록

    // 활동 로그 전체 조회

    // 사용자별 활동 로그 조회

    // 기간별 활동 로그 검색

}