package user.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import common.DBConnection;
import user.bean.UserBean;
import user.bean.UserDetailBean;

public class UserDAO {

	private static UserDAO dao;
	
	public static UserDAO getInstance() {
		if(dao==null) {
			dao=new UserDAO();
		}
		return dao;
	}//getInstance
	 

	
	public UserBean makeUserBean(ResultSet rs) throws SQLException{
		
		UserBean ub=new UserBean();
		 ub.setUser_id(rs.getString("user_id"));
         ub.setPermission(rs.getInt("permission"));
         ub.setStatus(rs.getString("status"));
         ub.setCreated_at(rs.getTimestamp("created_at"));
         ub.setLast_login_at(rs.getTimestamp("last_login_at"));
         
		 return ub;
	}//makeUserBean
	
 
	
	public UserBean UserLogin(String user_id,String user_pw){
		Connection conn=null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		
		UserBean ub=null;
		String sql="select * from users where user_id=? and user_pw=? and status='Y'";
		try {
		    conn = DBConnection.getInstance().getConnection();
			pstmt=conn.prepareStatement(sql);
			pstmt.setString(1, user_id);
			pstmt.setString(2, user_pw);
			rs=pstmt.executeQuery();
			if(rs.next()) {
				ub=makeUserBean(rs);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
			try {
				if(conn!=null)
	                conn.close();
				if(rs!=null)
					rs.close();
				if(pstmt!=null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return ub;
	} // 로그인 검사
	
	
	public int insertUser(UserBean ub,UserDetailBean udb){
		Connection conn=null;
		PreparedStatement pstmt = null;
		
		int cnt=-1;
		String sql="insert into users(user_id,user_pw,permission,status,created_at)\r\n"
				+" values(?,?,?,'Y',sysdate)";
		try {
		    conn = DBConnection.getInstance().getConnection();
			pstmt=conn.prepareStatement(sql);
			pstmt.setString(1, ub.getUser_id());
			pstmt.setString(2, ub.getUser_pw());
			pstmt.setInt(3, ub.getPermission());
			pstmt.executeUpdate();
			pstmt.close();
			
			String sql2="INSERT INTO users_detail(user_id,name,email,phone) VALUES(?,?,?,?)";
			pstmt=conn.prepareStatement(sql2);
			pstmt.setString(1, ub.getUser_id());
			pstmt.setString(2, udb.getName());
			pstmt.setString(3, udb.getEmail());
			pstmt.setString(4, udb.getPhone());
			System.out.println("아이디 : "+ub.getUser_id());
			System.out.println("이름 : "+udb.getName());
			System.out.println("이메일 : "+udb.getEmail());
			System.out.println("전화번호 : "+udb.getPhone());
			cnt=pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}finally {
			try {
				if(conn!=null)
	                conn.close();
				if(pstmt!=null)
					pstmt.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return cnt;
	} // 회원가입
	
	
	public ArrayList<UserBean> getAllUser(){
		Connection conn=null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		
		ArrayList<UserBean> lists=new ArrayList<UserBean>();
		
		String sql="select * from users order by created_at desc";
		
		try {
		    conn = DBConnection.getInstance().getConnection();
			pstmt=conn.prepareStatement(sql);
			rs=pstmt.executeQuery();
			while(rs.next()) {
				UserBean ub=makeUserBean(rs);
				lists.add(ub);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}finally{
	        try{
	            if(rs!=null)
	                rs.close();
	            if(pstmt!=null)
	                pstmt.close();
	            if(conn!=null)
	                conn.close();
	        }catch(SQLException e){
	            e.printStackTrace();
	        }
	    }
		return lists;
	} // 사용자 목록 조회

    // 사용자 상세 조회

    // 사용자 등록

    // 사용자 정보 수정

    // 사용자 비활성화

    // 권한 변경

    // 마지막 로그인 시간 갱신
}
