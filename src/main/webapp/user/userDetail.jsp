<%@page import="user.bean.UserBean"%>
<%@page import="user.bean.UserDetailBean"%>
<%@page import="user.bean.SupplyManagerBean"%>
<%@page import="user.bean.StorageManagerBean"%>
<%@page import="user.dao.UserDAO"%>
<%@page import="user.dao.UserDetailDAO"%>
<%@page import="user.dao.SupplyManagerDAO"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="masterdata.bean.SupplierBean"%>
<%@page import="masterdata.bean.StorageBean"%>
<%@page import="masterdata.dao.SupplierDAO"%>
<%@page import="masterdata.dao.StorageDAO"%>

<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    // 로그인 및 관리자 확인
    String loginUserId = (String)session.getAttribute("user_id");

    if(loginUserId == null) {
        response.sendRedirect(request.getContextPath() + "/user/login.jsp");
        return;
    }

    UserDAO udao = new UserDAO();

    if(udao.isAdmin(loginUserId) == false) {
        response.sendError(403);
        return;
    }

    // 사용자 아이디 확인
    String user_id = request.getParameter("user_id");

    if(user_id == null || user_id.equals("")) {
        response.sendRedirect("userList.jsp");
        return;
    }

    // 사용자 계정 조회
    UserBean ub = udao.getUser(user_id);

    // 사용자 상세정보 조회
    UserDetailDAO uddao = new UserDetailDAO();
    UserDetailBean udb = uddao.getUserDetail(user_id);

    if(ub == null || udb == null) {
        response.sendError(404);
        return;
    }

    String permissionName = "";

    if(ub.getPermission() == 1) {
        permissionName = "관리자";
    }
    else if(ub.getPermission() == 2) {
        permissionName = "공급업체";
    }
    else if(ub.getPermission() == 3) {
        permissionName = "창고 관리자";
    }

    String statusName = "정상";

    if("N".equals(ub.getStatus())) {
        statusName = "비활성";
    }

    // 소속 정보 조회
    String affiliation = "-";

    if(ub.getPermission() == 2) {

        SupplyManagerDAO smdao = new SupplyManagerDAO();
        SupplyManagerBean smb = smdao.getSupplyManager(user_id);

        if(smb != null) {
            SupplierDAO sdao = new SupplierDAO();
            SupplierBean sb = sdao.getSupplier(smb.getSupply_id());

            if(sb != null) {
                affiliation = sb.getSupply_name();
            }
        }
    }

    else if(ub.getPermission() == 3) {

        StorageManagerDAO smdao = new StorageManagerDAO();
        StorageManagerBean stmb = smdao.getStorageManager(user_id);

        if(stmb != null) {
            StorageDAO sdao = new StorageDAO();
            StorageBean sb = sdao.getStorage(stmb.getStorage_id());

            if(sb != null) {
                affiliation = sb.getStorage_name();
            }
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>사용자 상세정보</title>
</head>

<body>

<h2>사용자 상세정보</h2>

<table border="1" cellpadding="10" cellspacing="0">

    <tr>
        <th>아이디</th>
        <td><%=ub.getUser_id()%></td>
    </tr>

    <tr>
        <th>이름</th>
        <td><%=udb.getName()%></td>
    </tr>

    <tr>
        <th>이메일</th>
        <td><%=udb.getEmail()%></td>
    </tr>

    <tr>
        <th>전화번호</th>
        <td><%=udb.getPhone()%></td>
    </tr>

    <tr>
        <th>권한</th>
        <td><%=permissionName%></td>
    </tr>

    <tr>
        <th>소속</th>
        <td><%=affiliation%></td>
    </tr>

    <tr>
        <th>계정 상태</th>
        <td><%=statusName%></td>
    </tr>

    <tr>
        <th>가입일</th>
        <td><%=ub.getCreated_at()%></td>
    </tr>

</table>

<br>

<input type="button" value="정보 수정"
    onclick="location.href='userForm.jsp?user_id=<%=ub.getUser_id()%>'">

<input type="button" value="목록으로"
    onclick="location.href='userList.jsp'">

</body>
</html>