<%@page import="common.RoleUtil"%>
<%@ page import="common.SupplierUtil" %>
<%@ page import="common.StorageUtil" %>
<%@page import="common.AuthCheck"%>
<%@page import="common.HtmlUtil"%>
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

    if(loginUserId == null || loginUserId.isBlank()) {
        response.sendRedirect(request.getContextPath() + "/user/login.jsp");
        return;
    }

    UserDAO udao = UserDAO.getInstance();


    // 사용자 계정 조회
    UserBean ub = udao.getUser(loginUserId);

    // 사용자 상세정보 조회
    UserDetailDAO uddao = UserDetailDAO.getInstance();
    UserDetailBean udb = uddao.getUserDetail(loginUserId);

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
    long affiliationStorageId = 0;
    long affiliationSupplyId = 0;

    if(ub.getPermission() == 2) {

        SupplyManagerDAO smdao = SupplyManagerDAO.getInstance();
        SupplyManagerBean smb = smdao.getSupplyManager(loginUserId);

        if(smb != null) {
            SupplierDAO sdao = SupplierDAO.getInstance();
            SupplierBean sb = sdao.getSupplier(smb.getSupply_id());

            if(sb != null) {
                affiliation = SupplierUtil.label(sb.getSupply_name(), sb.getSupply_id());
                affiliationSupplyId = sb.getSupply_id();
            }
        }
    }

    else if(ub.getPermission() == 3) {

        StorageManagerDAO smdao = StorageManagerDAO.getInstance();
        StorageManagerBean stmb = smdao.getStorageManager(loginUserId);

        if(stmb != null) {
            StorageDAO sdao = StorageDAO.getInstance();
            StorageBean sb = sdao.getStorage(stmb.getStorage_id());

            if(sb != null) {
                affiliation = StorageUtil.label(sb.getStorage_name(), sb.getStorage_id());
                affiliationStorageId = sb.getStorage_id();
            }
        }
    }
%>
<%@ include file="/common/top.jsp" %>
<h2>사용자 상세정보</h2>

<table border="1" cellpadding="10" cellspacing="0">

    <tr>
        <th>아이디</th>
        <td><%=HtmlUtil.escape(ub.getUser_id())%></td>
    </tr>

    <tr>
        <th>이름</th>
        <td><%=HtmlUtil.escape(udb.getName())%></td>
    </tr>

    <tr>
        <th>이메일</th>
        <td><%=HtmlUtil.escape(udb.getEmail())%></td>
    </tr>

    <tr>
        <th>전화번호</th>
        <td><%=HtmlUtil.escape(udb.getPhone())%></td>
    </tr>

    <tr>
        <th>권한</th>
        <td><span class="role-label <%=RoleUtil.roleClass(ub.getPermission())%>"><%=RoleUtil.roleName(ub.getPermission())%></span></td>
    </tr>

    <tr>
        <th>소속</th>
        <td><span class="<%=affiliationStorageId > 0 ? "storage-label " + StorageUtil.colorClass(affiliationStorageId) : (affiliationSupplyId > 0 ? "supplier-label " + SupplierUtil.colorClass(affiliationSupplyId) : "")%>"><%=HtmlUtil.escape(affiliation)%></span></td>
    </tr>

    <tr>
        <th>계정 상태</th>
        <td><span class="badge <%="Y".equals(ub.getStatus()) ? "ok" : "no"%>"><%="Y".equals(ub.getStatus()) ? "활성" : "비활성"%></span></td>
    </tr>

    <tr>
        <th>가입일</th>
        <td><%=ub.getCreated_at()%></td>
    </tr>
	    <tr>
        <td colspan="2" style="text-align:center;">
			<input type="button" value="정보 수정" onclick="location.href='myInfoUpdate.jsp'">
            <% if(ub.getPermission()==1){ %>

                <input type="button" value="홈으로"
                    onclick="location.href='../common/adminMenu.jsp'">

            <% }else{ %>

                <input type="button" value="홈으로"
                    onclick="location.href='../common/dashboard.jsp'">

            <% } %>

        </td>
    </tr>
</table>

<%@ include file="/common/bottom.jsp" %>
