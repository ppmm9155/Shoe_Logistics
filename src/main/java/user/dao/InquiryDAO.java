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

	public int insertInquiry(InquiryBean bean) {

		Connection conn = null;
		PreparedStatement pstmt = null;

		String sql = "insert into inquiries(inquiry_id, user_id, title, content) values ";
		sql += "(inquiries_seq.nextval,?,?,?)";

		int cnt = -1;


		try {
			conn = DBConnection.getInstance().getConnection();

			pstmt = conn.prepareStatement(sql);

			pstmt.setString(1, bean.getUser_id());
			pstmt.setString(2, bean.getTitle());
			pstmt.setString(3, bean.getContent());

			cnt = pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if(pstmt!=null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}

		return cnt;
	}

	// 문의사항 전체 목록 조회

	// 본인 문의사항 목록 조회

	// 문의사항 상세 조회

	// 관리자 답변 등록

}