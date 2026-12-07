<%@page import="user.dao.InquiryDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ include file="/common/top.jsp" %>
<jsp:useBean id="sub_inquiry" class = "user.bean.InquiryBean"/>
<jsp:setProperty property="*" name="sub_inquiry"/>

<%
	InquiryDAO indao = InquiryDAO.getInstance();

	int cnt = indao.insertInquiry(sub_inquiry);
	
	if(cnt == 1) {
		response.sendRedirect("submit_inquiry.jsp");
	} else {
		%>
		<script type = "text/javascript">
			alert('입력이 안되어버린....');
		</script>
		<%
	}
%>

<%@ include file="/common/bottom.jsp" %>