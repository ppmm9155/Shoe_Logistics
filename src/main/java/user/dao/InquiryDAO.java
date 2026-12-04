package user.dao;

import java.sql.*;
import common.DBConnection;
import user.bean.InquiryBean;

public class InquiryDAO {

    private static final InquiryDAO instance = new InquiryDAO();

    private InquiryDAO() {
    }

    public static InquiryDAO getInstance() {
        return instance;
    }

    // 문의사항 등록

    // 문의사항 전체 목록 조회

    // 본인 문의사항 목록 조회

    // 문의사항 상세 조회

    // 관리자 답변 등록

}