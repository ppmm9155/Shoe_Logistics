<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="user.dao.UserDAO"%>
<%
request.setCharacterEncoding("UTF-8");

String adminId = (String) session.getAttribute("user_id");
if (adminId == null || adminId.trim().isEmpty())
	adminId = "admin";

String targetUserId = request.getParameter("user_id");
String status = request.getParameter("status");
if (status == null || (!"Y".equals(status) && !"N".equals(status)))
	status = "N";

if (targetUserId == null || targetUserId.trim().isEmpty()) {
	out.println("<script>alert('대상 아이디 없음'); history.back();</script>");
	return;
}

if ("N".equals(status) && targetUserId.equals(adminId)) {
	out.println("<script>alert('본인 계정은 비활성화할 수 없습니다.'); history.back();</script>");
	return;
}

if (new UserDAO().updateUserStatus(targetUserId, status, adminId)) {
	out.println("<script>alert('처리 완료'); location.href='userDetail.jsp?user_id=" + targetUserId + "';</script>");
} else {
	out.println("<script>alert('처리 실패'); history.back();</script>");
}
%>