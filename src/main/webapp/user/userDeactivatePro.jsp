<%@page import="common.AuthCheck"%>
<%@page import="java.net.URLEncoder"%>
<%@page import="user.dao.UserDAO"%>

<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

    // 로그인 및 관리자 확인
    String loginUserId = (String)session.getAttribute("user_id");

    if(loginUserId == null || loginUserId.isBlank()) {
        response.sendRedirect(request.getContextPath() + "/user/login.jsp");
        return;
    }

    UserDAO udao = UserDAO.getInstance();

    if(!AuthCheck.hasPermission(loginUserId, 1)) {
        response.sendError(403);
        return;
    }

    if(!request.getMethod().equalsIgnoreCase("POST")) {
        response.sendError(405);
        return;
    }

    String user_id = request.getParameter("user_id");

    int cnt = -1;

    String msg = "";
    String url = "userList.jsp";

    if(user_id == null || user_id.trim().equals("")) {
        msg = "사용자 아이디가 전달되지 않았습니다.";
    }
    else {
        cnt = udao.deactivateUser(user_id, loginUserId);

        if(cnt == 1) {
            msg = "계정 비활성화 성공";

            url = "userDetail.jsp?user_id="
                + URLEncoder.encode(user_id, "UTF-8");
        }
        else if(cnt == 0) {
            msg = "이미 비활성화되었거나 존재하지 않는 사용자입니다.";
        }
        else if(cnt == -2) {
            msg = "현재 로그인한 계정은 비활성화할 수 없습니다.";
        }
        else if(cnt == -3) {
            msg = "마지막 활성 관리자 계정은 비활성화할 수 없습니다.";
        }
        else {
            msg = "계정 비활성화 실패";

        }
    }
%>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>
