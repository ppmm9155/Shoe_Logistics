<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%
    // TOP의 로그아웃 폼에서 POST로 요청
    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.setHeader("Allow", "POST");
        response.sendError(405);
        return;
    }

    session.invalidate();
    response.sendRedirect(request.getContextPath() + "/user/login.jsp");
%>
