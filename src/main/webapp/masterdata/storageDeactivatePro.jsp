<%@page import="common.AuthCheck"%>
<%@page import="masterdata.dao.StorageDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%
request.setCharacterEncoding("UTF-8");

String loginUserId = (String)session.getAttribute("user_id");

if(loginUserId == null || loginUserId.trim().equals("")) {
    response.sendRedirect(request.getContextPath() + "/user/login.jsp");
    return;
}

if(!AuthCheck.hasPermission(loginUserId, 1)) {
    response.sendError(403);
    return;
}

if(!request.getMethod().equalsIgnoreCase("POST")) {
    response.sendError(405);
    return;
}

// 전달받은 창고 번호
String storage_id = request.getParameter("storage_id");

long storageId = 0;

String msg = "";
String url = "storageList.jsp";
try {
    storageId = Long.parseLong(storage_id);
} catch(NumberFormatException e) {
    storageId = 0;
}

// 창고 번호 확인
if(storageId <= 0 || storageId > 9999999999L) {
    msg = "올바르지 않은 창고 번호입니다.";
} else {
    // 창고 비활성화
    StorageDAO dao = StorageDAO.getInstance();

    int cnt = dao.deactivateStorage(storageId);

    if(cnt == 1) {
        msg = "창고 비활성화 성공";
        url = "storageDetail.jsp?storage_id=" + storageId;
    } else if(cnt == 0) {
        msg = "창고가 존재하지 않거나 이미 비활성화되었습니다.";
        url = "storageDetail.jsp?storage_id=" + storageId;
    } else {
        msg = "창고 비활성화 실패";
        url = "storageDetail.jsp?storage_id=" + storageId;
    }
}
%>
<script>
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>