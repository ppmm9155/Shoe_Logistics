<%@page import="common.AuthCheck"%>
<%@page import="user.dao.InquiryDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    if (!"POST".equals(request.getMethod())) {
        response.setHeader("Allow", "POST");
        response.sendError(405);
        return;
    }
    request.setCharacterEncoding("UTF-8");

    String user_id = (String) session.getAttribute("user_id");
    if (!AuthCheck.hasPermission(user_id, 1)) {
        response.sendError(403);
        return;
    }

    long inquiry_id = 0;
    try {
        inquiry_id = Long.parseLong(request.getParameter("inquiry_id"));
    } catch (NumberFormatException e) {
        inquiry_id = 0;
    }
    if (inquiry_id <= 0 || inquiry_id > 9_999_999_999L) {
        response.sendError(400, "문의사항 번호를 확인해 주세요.");
        return;
    }

    String answer = request.getParameter("answer");
    if (answer != null) {
        answer = answer.strip();
    }
    if (!InquiryDAO.isValidAnswer(answer)) {
        response.sendError(400, "답변 내용을 1000자 이내로 입력해 주세요.");
        return;
    }

    int cnt = InquiryDAO.getInstance().updateAnswer(inquiry_id, answer, user_id);
    if (cnt == 1) {
        response.sendRedirect("inquiryDetail.jsp?inquiry_id=" + inquiry_id);
        return;
    }
    if (cnt < 0) {
        response.sendError(500, "답변을 저장할 수 없습니다.");
        return;
    }
    response.setStatus(409);
%>
<script>
    alert('답변 대기 중인 문의에만 답변을 등록할 수 있습니다.');
    location.href = 'inquiryDetail.jsp?inquiry_id=<%= inquiry_id %>';
</script>
