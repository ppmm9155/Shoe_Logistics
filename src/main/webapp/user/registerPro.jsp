<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<% response.sendError(404); %>

<%-- 계정은 관리자 화면에서 등록해서 용도를 모르겠어가지고 일단 공개 회원가입 처리를 비활성화함
<%@page import="user.dao.UserDAO"%>
<% request.setCharacterEncoding("UTF-8"); %>

<jsp:useBean id="ub" class="user.bean.UserBean"/>
<jsp:setProperty property="*" name="ub"/>
<jsp:useBean id="udb" class="user.bean.UserDetailBean"/>
<jsp:setProperty property="*" name="udb"/>

<%
	
	String user_pw2=request.getParameter("user_pw2");
	
	
	UserDAO dao=UserDAO.getInstance();
	
	int cnt=dao.insertUser(ub,udb);
	String msg,url;
	if(cnt>0){
		msg="회원가입 성공!";
		url="login.jsp";
	}else{
		msg="회원가입 실패";
		url="register.jsp";
	}
%>
<script type="text/javascript">
	alert("<%=msg%>");
	location.href="<%=url%>";
</script>
--%>
