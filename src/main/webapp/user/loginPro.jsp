<%@page import="user.bean.UserBean"%>
<%@page import="user.dao.UserDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    if (!"POST".equals(request.getMethod())) {
        response.setHeader("Allow", "POST");
        response.sendError(405);
        return;
    }
    request.setCharacterEncoding("UTF-8");

    String user_id = request.getParameter("user_id");
    String user_pw = request.getParameter("user_pw");
    UserBean ub = UserDAO.getInstance().UserLogin(user_id, user_pw);

    if (ub != null) {
        // 계정·소속 검사와 DB 기록이 완료된 사용자만 세션 생성
        request.changeSessionId();
        session.setAttribute("user_id", ub.getUser_id());
        session.setAttribute("permission", ub.getPermission());
        response.sendRedirect(request.getContextPath() + "/common/dashboard.jsp");
        return;
    }
%>
<script type="text/javascript">
    alert("로그인할 수 없습니다. 아이디, 비밀번호 또는 계정 상태를 확인하세요.");
    location.href = "login.jsp";
</script>
