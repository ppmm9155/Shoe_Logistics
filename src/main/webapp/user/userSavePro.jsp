<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="user.bean.*, user.dao.*" %>
<%
    request.setCharacterEncoding("UTF-8");

    String adminId = (String) session.getAttribute("user_id");
    if (adminId == null || adminId.trim().isEmpty()) adminId = "admin";

    String mode = request.getParameter("mode");
    String userId = request.getParameter("user_id");
    String userPw = request.getParameter("user_pw");
    String permStr = request.getParameter("permission");
    String name = request.getParameter("name");
    String email = request.getParameter("email");
    String phone = request.getParameter("phone");

    if (userId == null || userId.trim().isEmpty()) {
        out.println("<script>alert('아이디 누락'); history.back();</script>");
        return;
    }

    userId = userId.trim();
    int permission = (permStr != null && !permStr.isEmpty()) ? Integer.parseInt(permStr) : 1;

    long orgId = 0;
    if (permission == 2 && request.getParameter("supply_id") != null && !request.getParameter("supply_id").isEmpty()) {
        orgId = Long.parseLong(request.getParameter("supply_id"));
    } else if (permission == 3 && request.getParameter("storage_id") != null && !request.getParameter("storage_id").isEmpty()) {
        orgId = Long.parseLong(request.getParameter("storage_id"));
    }

    UserDAO userDAO = new UserDAO();
    UserBean user = new UserBean();
    user.setUser_id(userId);
    user.setUser_pw(userPw != null ? userPw.trim() : "");
    user.setPermission(permission);

    UserDetailBean detail = new UserDetailBean();
    detail.setUser_id(userId);
    detail.setName(name);
    detail.setEmail(email);
    detail.setPhone(phone);

    if ("update".equals(mode)) {
        if (userDAO.updateUser(user, detail, adminId)) {
            out.println("<script>alert('수정 완료'); location.href='userDetail.jsp?user_id=" + userId + "';</script>");
        } else {
            out.println("<script>alert('수정 실패'); history.back();</script>");
        }
    } else {
        if (userDAO.isDuplicateId(userId)) {
            out.println("<script>alert('중복 아이디'); history.back();</script>");
            return;
        }
        if (userDAO.insertUser(user, detail, orgId, adminId)) {
            out.println("<script>alert('등록 완료'); location.href='userDetail.jsp?user_id=" + userId + "';</script>");
        } else {
            out.println("<script>alert('등록 실패'); history.back();</script>");
        }
    }
%>