<%@page import="masterdata.dao.StorageDAO"%>
<%@page import="user.bean.StorageManagerBean"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="common.AuthCheck"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%

    request.setCharacterEncoding("UTF-8");

    String msg = null;
    String url = null;
    String userId = (String) session.getAttribute("user_id");


    if (userId == null || userId.isBlank()) {
        msg = "로그인이 필요합니다.";
        url = "../user/login.jsp";
    } else if (AuthCheck.hasPermission(userId, 1)) {

    } else if (AuthCheck.hasPermission(userId, 3)) {
        StorageManagerBean manager = StorageManagerDAO.getInstance().getStorageManager(userId);
        if (manager == null) {
            msg = "소속 창고업체 정보를 찾을 수 없습니다.";
            url = "../common/dashboard.jsp";
        }
    } else {
        msg = "창고 등록 및 수정 권한이 없습니다.";
        url = "storageList.jsp";
    }


    if (msg == null) {
        if (!"POST".equalsIgnoreCase(request.getMethod())
                || !"1".equals(request.getParameter("check"))) {
            msg = "잘못된 접근입니다.";
            url = "storageForm.jsp";
        }
    }


    if (msg == null) {
        String name    = request.getParameter("storage_name");
        String address = request.getParameter("address");
        String phone   = request.getParameter("phone");

        if (name == null || name.isBlank()
                || address == null || address.isBlank()
                || phone == null || phone.isBlank()) {
            msg = "필수 항목을 모두 입력해주세요.";
            url = "storageForm.jsp";
        }
    }

    if (msg != null) {
%>
<script>
    alert('<%= msg %>');
    location.href = '<%= url %>';
</script>
<%
        return;
    }
%>

<jsp:useBean id="storagebean" class="masterdata.bean.StorageBean"/>
<jsp:setProperty property="*" name="storagebean"/>

<%
    int cnt = StorageDAO.getInstance().insertStorage(storagebean);

    if (cnt == 1) {
        response.sendRedirect("storageList.jsp");
        return;
    }
%>
<script>
    alert('입력되지 않았습니다.');
    location.href = "storageForm.jsp";
</script>