<%@page import="user.bean.UserBean"%>
<%@page import="user.dao.UserDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
login.jsp => loginPro.jsp<br>
<%
	String user_id=request.getParameter("user_id");
	String user_pw=request.getParameter("user_pw");
	String contextPath = request.getContextPath();
	
	String viewPage=null;
	
	UserDAO dao=UserDAO.getInstance(); 
	UserBean ub=dao.UserLogin(user_id,user_pw); 
	
	if(ub!=null){ //로그인 성공
		
		//로그인 성공 시 세션 ID 갱신 
		request.changeSessionId();
	
		if(ub.getPermission()==1){
			viewPage=contextPath + "/common/adminMenu.jsp";
		}else if(ub.getPermission()==2){
			viewPage=contextPath + "/common/dashboard.jsp";
		}else if(ub.getPermission()==3){
			viewPage=contextPath + "/common/dashboard.jsp";
		}
		session.setAttribute("user_id",ub.getUser_id());
		session.setAttribute("permission",ub.getPermission());
		
	}else{ //로그인 실패  
		viewPage=contextPath + "/user/login.jsp";

%>
	
<script type="text/javascript">
	alert("아이디 또는 비밀번호를 확인하세요.")
</script>

<% } %>

<script type="text/javascript">
	location.href="<%=viewPage%>";
</script> 