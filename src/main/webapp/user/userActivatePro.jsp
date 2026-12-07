<%@page import="common.AuthCheck"%>
<%@page import="user.dao.UserDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

    // 현재 로그인한 관리자만 계정을 활성화할 수 있음
    String loginUserId = (String) session.getAttribute("user_id");

    if (loginUserId == null || loginUserId.isBlank()) {
        response.sendRedirect("login.jsp");
        return;
    }

    if (!AuthCheck.hasPermission(loginUserId, 1)) {
        response.sendError(403);
        return;
    }

    // 계정 상태 변경은 POST 요청만 허용
    if (!"POST".equals(request.getMethod())) {
        response.setHeader("Allow", "POST");
        response.sendError(405);
        return;
    }

    // 대상 아이디가 없으면 DB 변경 전에 요청을 종료
    String user_id = request.getParameter("user_id");
    if (user_id == null || user_id.isBlank()) {
        response.sendError(400);
        return;
    }

    UserDAO dao = UserDAO.getInstance();
    int cnt = dao.activateUser(user_id);

    String msg;

    if(cnt>0){
        msg="계정 활성화 성공";
    }else{
        msg="계정 활성화 실패";
    }
%>

<script type="text/javascript">
    alert("<%=msg%>");
</script>

<%
    String url="userDetail.jsp?user_id="
        +java.net.URLEncoder.encode(user_id, "UTF-8");
%>

<script type="text/javascript">
    location.href="<%=url%>";
</script>
