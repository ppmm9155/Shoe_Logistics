<%@page import="common.AuthCheck"%>
<%@page import="user.dao.UserDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    String loginUserId=(String)session.getAttribute("user_id");

    if(loginUserId==null || loginUserId.isBlank()){
        response.sendRedirect("login.jsp");
        return;
    }

    if(!AuthCheck.hasPermission(loginUserId,1)){
        response.sendError(403);
        return;
    }

    if(!"POST".equals(request.getMethod())){
        response.sendError(405);
        return;
    }

    String user_id=request.getParameter("user_id");

    UserDAO dao=UserDAO.getInstance();
    int cnt=dao.activateUser(user_id); 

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