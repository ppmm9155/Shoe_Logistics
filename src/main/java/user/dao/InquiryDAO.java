package user.dao;

import java.nio.charset.StandardCharsets;
import java.sql.*;
import java.util.ArrayList;

import common.DBConnection;
import user.bean.InquiryBean;
public class InquiryDAO {

	public static final int ANSWER_MAX_LENGTH = 1000;

	// InquiryDAO 싱글톤
	private static InquiryDAO idao;

	public static synchronized InquiryDAO getInstance() {
		if(idao == null) {
			idao = new InquiryDAO();
		}
		return idao;
	}
	private InquiryDAO() {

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
		}finally{
            try {
            	if(pstmt != null) {
            		pstmt.close();
            	}
            	if(conn != null) {
            		conn.close();
            	}
            }catch(SQLException e) {
            	e.printStackTrace();
            }
        }

		return cnt;
	}

	// 문의사항 전체 목록 조회 (관리자용)
	public ArrayList<InquiryBean> selectAll(){
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		String sql = "select i.*, u.permission, ud.name "
				+ "from inquiries i "
				+ "inner join users u "
				+ "    on i.user_id = u.user_id "
				+ "inner join users_detail ud "
				+ "    on u.user_id = ud.user_id "
				+ "order by i.inquiry_id desc ";

		ArrayList<InquiryBean> lists = new ArrayList<InquiryBean>();
		try {
			// DB접속
			conn = DBConnection.getInstance().getConnection();
			//분석
			pstmt = conn.prepareStatement(sql);

			rs = pstmt.executeQuery();

			while(rs.next()) {
				InquiryBean Ib = new InquiryBean();
				Ib = makeInquiryList(rs);

				lists.add(Ib);

			}

		}catch(Exception e) {
			e.printStackTrace();
		}finally {
			try {
				if(rs != null) {
					rs.close();
				}
				if(pstmt != null) {
					pstmt.close();
				}
				if(conn != null) {
					conn.close();
				}
			}catch(SQLException e) {
				e.printStackTrace();
			}
		}

		return lists;
	} //selectAll

	// 본인 문의사항 목록 조회
	// Inquiry 와 users 테이블 교집합 join 이후
	// where 절로 inquiry_id 로 조건을 줘서 본인 문의사항만 목록 조회
	// 공급업체와 창고 관리자가 본인의 문의사항만 조회하는 메서드
	public ArrayList<InquiryBean> selectByUser_id(String user_id){
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		String sql = "select i.*, u.permission, ud.name "
				+ "from inquiries i "
				+ "inner join users u on i.user_id = u.user_id "
				+ "inner join users_detail ud on u.user_id = ud.user_id "
				+ "where i.user_id = ? "
				+ "order by i.inquiry_id desc ";

		ArrayList<InquiryBean> lists = new ArrayList<InquiryBean>();
		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, user_id);

			rs = pstmt.executeQuery();

			while(rs.next()) {
				InquiryBean Ib = new InquiryBean();
				Ib = makeInquiryList(rs);

				lists.add(Ib);
			}

		}catch(Exception e) {
			e.printStackTrace();
		}finally {
			try {
				if(rs != null) {
					rs.close();
				}
				if(pstmt != null) {
					pstmt.close();
				}
				if(conn != null) {
					conn.close();
				}
			}catch(SQLException e) {
				e.printStackTrace();
			}
		}
		return lists;
	} // selectByUser_id


	// 문의사항 전체 건수 조회
	public int getInquiryCount(String user_id, boolean pendingOnly){
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		String sql = "select count(*) as cnt "
				+ "from inquiries i "
				+ "inner join users u on i.user_id = u.user_id "
				+ "inner join users_detail ud on u.user_id = ud.user_id "
				+ "where exists (select 1 from users viewer "
                + "where viewer.user_id = ? and viewer.status = 'Y' "
                + "and (viewer.permission = 1 or "
                + "(viewer.permission in (2, 3) and i.user_id = viewer.user_id))) "
                + (pendingOnly ? "and i.status = 'PENDING' " : "");

		int count = -1;
		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, user_id);

			rs = pstmt.executeQuery();

			if(rs.next()){
                count = rs.getInt("cnt");
            }

		}catch(Exception e) {
			e.printStackTrace();
		}finally {
			try {
				if(rs != null) {
					rs.close();
				}
				if(pstmt != null) {
					pstmt.close();
				}
				if(conn != null) {
					conn.close();
				}
			}catch(SQLException e) {
				e.printStackTrace();
			}
		}
		return count;
	} //getInquiryCount


	// 문의사항 페이지 조회
	public ArrayList<InquiryBean> selectInquiryList(String user_id, boolean pendingOnly, int startRow, int endRow){
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		String sql = "select i.*, u.permission, ud.name "
				+ "from inquiries i "
				+ "inner join users u on i.user_id = u.user_id "
				+ "inner join users_detail ud on u.user_id = ud.user_id "
				+ "where exists (select 1 from users viewer "
                + "where viewer.user_id = ? and viewer.status = 'Y' "
                + "and (viewer.permission = 1 or "
                + "(viewer.permission in (2, 3) and i.user_id = viewer.user_id))) "
                + (pendingOnly ? "and i.status = 'PENDING' " : "")
                + "order by i.inquiry_id desc ";

		ArrayList<InquiryBean> lists = new ArrayList<InquiryBean>();
		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement("select * from (select rownum as rank, t.* from ("
                + sql + ") t) where rank between ? and ? order by rank");
			pstmt.setString(1, user_id);
            pstmt.setInt(2, startRow);
            pstmt.setInt(3, endRow);

			rs = pstmt.executeQuery();

			while(rs.next()) {
				InquiryBean Ib = new InquiryBean();
				Ib = makeInquiryList(rs);

				lists.add(Ib);
			}

		}catch(Exception e) {
            e.printStackTrace();
            return null;
		}finally {
			try {
				if(rs != null) {
					rs.close();
				}
				if(pstmt != null) {
					pstmt.close();
				}
				if(conn != null) {
					conn.close();
				}
			}catch(SQLException e) {
				e.printStackTrace();
			}
		}
		return lists;
	} //selectInquiryList


	// 관리자 또는 작성자 본인의 문의사항 상세 조회
	public InquiryBean selectByinquiryId(long inquiry_id, String user_id) {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		String sql = "select i.*, u.permission, ud.name "
				+ "from inquiries i "
				+ "inner join users u "
				+ "on i.user_id = u.user_id "
				+ "inner join users_detail ud "
				+ "on u.user_id = ud.user_id  "
				+ "where i.inquiry_id = ? "
				+ "and exists (select 1 from users viewer "
				+ "where viewer.user_id = ? and viewer.status = 'Y' "
				+ "and (viewer.permission = 1 "
				+ "or (viewer.permission in (2, 3) and i.user_id = viewer.user_id)))";

		InquiryBean Ib = null;

		try {
			conn = DBConnection.getInstance().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, inquiry_id);
			pstmt.setString(2, user_id);

			rs = pstmt.executeQuery();

			if (rs.next()) {
				Ib = makeInquiryList(rs);

			}

		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null) {
					rs.close();
				}
				if (pstmt != null) {
					pstmt.close();
				}
				if (conn != null) {
					conn.close();
				}
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}

		return Ib;
	}

	// 관리자 답변 등록 (실습한 board의 답글작성과 같음)

	// makeInquiryDTO
	public InquiryBean makeInquiry(ResultSet rs) throws SQLException {
		InquiryBean Ib = new InquiryBean();

		Ib.setInquiry_id(rs.getLong("inquiry_id"));
		Ib.setUser_id(rs.getString("user_id"));
		Ib.setTitle(rs.getString("title"));
		Ib.setContent(rs.getString("content"));
		// PENDING : 답변안됨
		// ANSWERED: 관리자가 문의사항 답변완료
		Ib.setStatus(rs.getString("status"));
		Ib.setCreated_at(rs.getTimestamp("created_at"));
		Ib.setAnswer(rs.getString("answer"));
		Ib.setAnswered_by(rs.getString("answered_by"));
		Ib.setAnswered_at(rs.getTimestamp("answered_at"));

		return Ib;
	}

	// 문의사항 목록 조회용 Bean 변환
	public InquiryBean makeInquiryList(ResultSet rs) throws SQLException {

		InquiryBean Ib = makeInquiry(rs);

		Ib.setName(rs.getString("name"));
		Ib.setPermission(rs.getInt("permission"));

		return Ib;
	}

	public static boolean isValidAnswer(String answer) {
		return answer != null && !answer.isBlank()
				&& answer.length() <= ANSWER_MAX_LENGTH
				&& answer.getBytes(StandardCharsets.UTF_8).length <= 3000;
	} //isValidAnswer

	// 관리자 문의사항 답변 등록 및 수정
	public int updateAnswer(long inquiry_id, String answer, String answered_by) {
		int cnt = -1;

		Connection conn = null;
		PreparedStatement pstmt = null;

		String sql = "update inquiries "
				+ "set answer = ?, answered_by = ?, answered_at = sysdate, status = 'ANSWERED' "
				+ "where inquiry_id = ? and status in ('PENDING', 'ANSWERED') "
				+ "and exists (select 1 from users admin_user "
				+ "where admin_user.user_id = ? and admin_user.permission = 1 and admin_user.status = 'Y')";

		if (inquiry_id <= 0 || inquiry_id > 9_999_999_999L || !isValidAnswer(answer)
				|| answered_by == null || answered_by.isBlank()) {
			return 0;
		}

		try {
			conn = DBConnection.getInstance().getConnection();

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, answer);
			pstmt.setString(2, answered_by);
			pstmt.setLong(3, inquiry_id);
			pstmt.setString(4, answered_by);

			cnt = pstmt.executeUpdate();

		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (pstmt != null) {
					pstmt.close();
				}
			} catch (SQLException e) {
				e.printStackTrace();
			}
			try {
				if (conn != null) {
					conn.close();
				}
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}

		return cnt;
	} //updateAnswer

}
