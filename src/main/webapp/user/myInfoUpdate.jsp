<%@page import="common.RoleUtil"%>
<%@ page import="common.SupplierUtil" %>
<%@ page import="common.StorageUtil" %>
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
    // 로그인 여부 확인
    String loginUserId = (String)session.getAttribute("user_id");

    if(loginUserId == null || loginUserId.isBlank()) {
        response.sendRedirect(request.getContextPath() + "/user/login.jsp");
        return;
    }

    // 사용자 계정 조회
    UserDAO udao = UserDAO.getInstance();
    UserBean ub = udao.getUser(loginUserId);

    // 사용자 상세정보 조회
    UserDetailDAO uddao = UserDetailDAO.getInstance();
    UserDetailBean udb = uddao.getUserDetail(loginUserId);

    if(ub == null || udb == null) {
        response.sendError(404);
        return;
    }

    if(!"Y".equals(ub.getStatus())){
        response.sendError(403);
        return;
    }

    // 권한 확인
    String permissionName = "";

    if(ub.getPermission() == 1) {
        permissionName = "관리자";

    }else if(ub.getPermission() == 2) {
        permissionName = "공급업체";

    }else if(ub.getPermission() == 3) {
        permissionName = "창고 관리자";

    }else{
        response.sendError(403);
        return;
    }

    String statusName = "정상";
    String affiliationName = "-";
    long affiliationStorageId = 0;
    long affiliationSupplyId = 0;

    // 공급업체 소속 조회
    if(ub.getPermission() == 2){

        affiliationName = "미등록";

        SupplyManagerDAO smdao = SupplyManagerDAO.getInstance();
        SupplyManagerBean smb = smdao.getSupplyManager(loginUserId);

        if(smb != null){

            SupplierDAO sdao = SupplierDAO.getInstance();
            SupplierBean sb = sdao.getSupplier(smb.getSupply_id());

            if(sb != null){
                affiliationName = SupplierUtil.label(sb.getSupply_name(), sb.getSupply_id());
                affiliationSupplyId = sb.getSupply_id();
            }
        }

    // 창고 소속 조회
    }else if(ub.getPermission() == 3){

        affiliationName = "미등록";

        StorageManagerDAO smdao = StorageManagerDAO.getInstance();
        StorageManagerBean stmb = smdao.getStorageManager(loginUserId);

        if(stmb != null){

            StorageDAO sdao = StorageDAO.getInstance();
            StorageBean sb = sdao.getStorage(stmb.getStorage_id());

            if(sb != null){
                affiliationName = StorageUtil.label(sb.getStorage_name(), sb.getStorage_id());
                affiliationStorageId = sb.getStorage_id();
            }
        }
    }
%>

<%@ include file="/common/top.jsp" %>
<script src="<%=request.getContextPath()%>/assets/js/validation.js"></script>
<h2 align="center">내 정보 수정</h2>

<form action="myInfoUpdatePro.jsp" method="post" novalidate onsubmit="return checkMyInfoForm(this);">

<table border="1" cellpadding="10" cellspacing="0">

    <tr>
        <th>아이디</th>
        <td><%=HtmlUtil.escape(ub.getUser_id())%></td>
    </tr>

    <tr>
        <th>이름</th>
        <td>
            <input type="text" name="name"
            value="<%=HtmlUtil.escape(udb.getName())%>"
            maxlength="90">
        </td>
    </tr>

    <tr>
        <th>이메일</th>
        <td>
             <input type="email" name="email"
            value="<%=udb.getEmail()==null ? "" : HtmlUtil.escape(udb.getEmail())%>"
            maxlength="254">
        </td>
    </tr>

    <tr>
        <th>전화번호</th>
        <td>
           <input type="text" name="phone"
            value="<%=udb.getPhone()==null ? "" : HtmlUtil.escape(udb.getPhone())%>"
            maxlength="20">
        </td>
    </tr>

    <tr>
        <th>권한</th>
        <td><span class="role-label <%=RoleUtil.roleClass(ub.getPermission())%>"><%=RoleUtil.roleName(ub.getPermission())%></span></td>
    </tr>

    <tr>
        <th>소속</th>
        <td>
           <span class="<%=affiliationStorageId > 0 ? "storage-label " + StorageUtil.colorClass(affiliationStorageId) : (affiliationSupplyId > 0 ? "supplier-label " + SupplierUtil.colorClass(affiliationSupplyId) : "")%>"><%=HtmlUtil.escape(affiliationName)%></span>
        </td>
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

            <input type="submit" value="정보 수정">

            <input type="reset" value="초기화">

            <input type="button" value="취소"
                onclick="location.href='myInfo.jsp'">

        </td>
    </tr>

</table>

</form>
<script type="text/javascript">

    function checkMyInfoForm(form){

        if(!checkRequired(form.name, "이름")) return false;
        if(!checkMaxLength(form.name, "이름", 90)) return false;

        if(!checkRequired(form.email, "이메일")) return false;
        if(!checkMaxLength(form.email, "이메일", 254)) return false;
        if(!checkEmail(form.email, "이메일")) return false;

        if(!checkRequired(form.phone, "전화번호")) return false;
        if(!checkMaxLength(form.phone, "전화번호", 20)) return false;
        if(!checkPhone(form.phone, "전화번호")) return false;

        return true;
    }

</script>
<%@ include file="/common/bottom.jsp" %>