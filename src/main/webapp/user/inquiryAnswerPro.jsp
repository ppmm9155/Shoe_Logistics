<%@page import="common.AuthCheck"%>
<%@page import="user.dao.InquiryDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    String user_id = (String) session.getAttribute("user_id");

    if (user_id == null || !AuthCheck.hasPermission(user_id, 1)) {
%>
<script>
    alert('관리자만 답변할 수 있습니다.');
    location.href = 'inquiryList.jsp';
</script>
<%
        return;
    }

    int inquiry_id = Integer.parseInt(request.getParameter("inquiry_id"));
    String answer = request.getParameter("answer");

    int cnt = InquiryDAO.getInstance().updateAnswer(inquiry_id, answer, user_id); 

    if (cnt == 1) {
        response.sendRedirect("inquiryDetail.jsp?inquiry_id=" + inquiry_id);
        return;
    }
%>
<script>
    alert('답변이 등록되지 않았습니다.');
    history.back();
</script>