<%@page import="common.AuthCheck"%>
<%@page import="common.HtmlUtil"%>
<%@page import="java.util.ArrayList"%>
<%@page import="user.bean.UserBean"%>
<%@page import="user.bean.UserDetailBean"%>
<%@page import="user.dao.UserDAO"%>
<%@page import="user.dao.UserDetailDAO"%>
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

    if(!AuthCheck.hasPermission(loginUserId, 1)) {
        response.sendError(403);
        return;
    }

    // 기존 사용자 수정 여부 확인
    String user_id = request.getParameter("user_id");

    boolean isUpdate = false;

    UserBean ub = null;
    UserDetailBean udb = null;

    if(user_id != null && !user_id.equals("")) {

        ub = udao.getUser(user_id);

        UserDetailDAO uddao = UserDetailDAO.getInstance();
        udb = uddao.getUserDetail(user_id);

        if(ub == null || udb == null) {
            response.sendError(404);
            return;
        }

        isUpdate = true;
    }

    // 활성 공급업체 및 창고 목록 조회
    SupplierDAO sdao = SupplierDAO.getInstance();
    StorageDAO stdao = StorageDAO.getInstance();

    ArrayList<SupplierBean> supplyList =
        new ArrayList<SupplierBean>();

    ArrayList<StorageBean> storageList =
        new ArrayList<StorageBean>();

    if(isUpdate == false) {
        supplyList = sdao.getActiveSupplierList();
        storageList = stdao.getActiveStorageList();
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>사용자 등록 및 수정</title>
<script src="<%=request.getContextPath()%>/assets/js/validation.js"></script>
</head>

<body>

<%
    if(isUpdate) {
%>
        <h2>사용자 정보 수정</h2>
<%
    }
    else {
%>
        <h2>사용자 등록</h2>
<%
    }
%>

<form action="userSavePro.jsp" method="post" novalidate
      onsubmit="return checkUserForm(this, <%= isUpdate %>);">

<%
    if(isUpdate) {
%>
    <input type="hidden" name="mode" value="update">
    <input type="hidden" name="user_id"
        value="<%=HtmlUtil.escape(ub.getUser_id())%>">

    <table border="1" cellpadding="10" cellspacing="0">

        <tr>
            <th>아이디</th>
            <td><%=HtmlUtil.escape(ub.getUser_id())%></td>
        </tr>

        <tr>
            <th>이름</th>
            <td>
                <input type="text" name="name"
                    value="<%=HtmlUtil.escape(udb.getName())%>" maxlength="90">
            </td>
        </tr>

        <tr>
            <th>이메일</th>
            <td>
                <input type="email" name="email"
                    value="<%=HtmlUtil.escape(udb.getEmail())%>" maxlength="254">
            </td>
        </tr>

        <tr>
            <th>전화번호</th>
            <td>
                <input type="text" name="phone"
                    value="<%=HtmlUtil.escape(udb.getPhone())%>" maxlength="20">
            </td>
        </tr>
    </table>
<%
    }
    else {
%>
    <input type="hidden" name="mode" value="insert">

    <table border="1" cellpadding="10" cellspacing="0">

        <tr>
            <th>아이디</th>
            <td>
                <input type="text" name="user_id" maxlength="15">
            </td>
        </tr>

        <tr>
            <th>비밀번호</th>
            <td>
                <input type="password" name="user_pw" maxlength="15">
            </td>
        </tr>

        <tr>
            <th>이름</th>
            <td>
                <input type="text" name="name" maxlength="90">
            </td>
        </tr>

        <tr>
            <th>이메일</th>
            <td>
                <input type="email" name="email" maxlength="254">
            </td>
        </tr>

        <tr>
            <th>전화번호</th>
            <td>
                <input type="text" name="phone" maxlength="20">
            </td>
        </tr>

        <tr>
            <th>권한</th>
            <td>
                <select name="permission" id="permission"
                    onchange="changePermission()">

                    <option value="">선택하세요</option>
                    <option value="1">관리자</option>
                    <option value="2">공급업체</option>
                    <option value="3">창고 관리자</option>

                </select>
            </td>
        </tr>

        <tr id="supplyRow" style="display:none;">
            <th>공급업체</th>
            <td>
                <select name="supply_id" id="supply_id" disabled>

                    <option value="">공급업체 선택</option>

<%
                    for(int i = 0; i < supplyList.size(); i++) {
                        SupplierBean sb = supplyList.get(i);
%>
                    <option value="<%=sb.getSupply_id()%>">
                        <%=HtmlUtil.escape(sb.getSupply_name())%>
                    </option>
<%
                    }
%>
                </select>
            </td>
        </tr>

        <tr id="storageRow" style="display:none;">
            <th>담당 창고</th>
            <td>
                <select name="storage_id" id="storage_id" disabled>

                    <option value="">창고 선택</option>

<%
                    for(int i = 0; i < storageList.size(); i++) {
                        StorageBean sb = storageList.get(i);
%>
                    <option value="<%=sb.getStorage_id()%>">
                        <%=HtmlUtil.escape(sb.getStorage_name())%>
                    </option>
<%
                    }
%>
                </select>
            </td>
        </tr>
    </table>

<%
    }
%>
    <br>

    <input type="submit" value="저장하기">
    <input type="reset" value="초기화">
    <input type="button" value="목록으로"
        onclick="location.href='userList.jsp'">
</form>

<script type="text/javascript">

    function changePermission() {

        var permission = document.getElementById("permission").value;

        var supplyRow = document.getElementById("supplyRow");
        var storageRow = document.getElementById("storageRow");

        var supplyId = document.getElementById("supply_id");
        var storageId = document.getElementById("storage_id");

        supplyRow.style.display = "none";
        storageRow.style.display = "none";

        supplyId.disabled = true;
        storageId.disabled = true;

        supplyId.required = false;
        storageId.required = false;

        if(permission == "2") {

            supplyRow.style.display = "";
            supplyId.disabled = false;
            supplyId.required = true;
        }
        else if(permission == "3") {

            storageRow.style.display = "";
            storageId.disabled = false;
            storageId.required = true;
        }
    }


    function checkUserForm(form, isUpdate) {


        if (!isUpdate) {
            if (!checkRequired(form.user_id, "아이디")) return false;
            if (!checkMaxLength(form.user_id, "아이디", 15)) return false;
            if (!checkRequired(form.user_pw, "비밀번호")) return false;
            if (!checkMaxLength(form.user_pw, "비밀번호", 15)) return false;
        }


        if (!checkRequired(form.name, "이름")) return false;
        if (!checkMaxLength(form.name, "이름", 90)) return false;
        if (!checkRequired(form.email, "이메일")) return false;
        if (!checkEmail(form.email, "이메일")) return false;
        if (!checkRequired(form.phone, "전화번호")) return false;
        if (!checkPhone(form.phone, "전화번호")) return false;


        if (!isUpdate) {
            if (!optionCheck(form.permission, "권한")) return false;

            if (form.permission.value == "2") {
                if (!optionCheck(form.supply_id, "공급업체")) return false;
            }
            else if (form.permission.value == "3") {
                if (!optionCheck(form.storage_id, "담당 창고")) return false;
            }
        }

        return true;
    }
</script>

</body>