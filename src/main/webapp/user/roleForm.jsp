<%@ page import="common.RoleUtil" %>
<%@ page import="common.SupplierUtil" %>
<%@ page import="common.StorageUtil" %>
<%@page import="common.AuthCheck"%>
<%@page import="common.HtmlUtil"%>
<%@page import="java.util.ArrayList"%>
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
    // 로그인 확인
    String loginUserId = (String)session.getAttribute("user_id");

    if(loginUserId == null || loginUserId.isBlank()){
        response.sendRedirect(request.getContextPath()+"/user/login.jsp");
        return;
    }

    // 관리자 권한 확인
    if(!AuthCheck.hasPermission(loginUserId, 1)){
        response.sendError(403);
        return;
    }

    // 변경할 사용자 아이디
    String user_id = request.getParameter("user_id");

    if(user_id == null || user_id.isBlank()){
        response.sendError(400);
        return;
    }

    // 본인의 권한 변경 방지
    if(loginUserId.equals(user_id)){
        response.sendError(403);
        return;
    }

    // 사용자 정보 조회
    UserDAO udao = UserDAO.getInstance();
    UserBean ub = udao.getUser(user_id);

    UserDetailDAO uddao = UserDetailDAO.getInstance();
    UserDetailBean udb = uddao.getUserDetail(user_id);

    if(ub == null || udb == null){
        response.sendError(404);
        return;
    }

    // 현재 권한 및 소속 정보
    String permissionName = "";
    String affiliationName = "-";
    long affiliationStorageId = 0;
    long affiliationSupplyId = 0;

    long supply_id = 0;
    long storage_id = 0;

    SupplierDAO sdao = SupplierDAO.getInstance();
    StorageDAO stdao = StorageDAO.getInstance();

    if(ub.getPermission() == 1){

        permissionName = "관리자";

    }else if(ub.getPermission() == 2){

        permissionName = "공급업체";
        affiliationName = "미등록";

        SupplyManagerDAO smdao = SupplyManagerDAO.getInstance();
        SupplyManagerBean smb = smdao.getSupplyManager(user_id);

        if(smb != null){

            supply_id = smb.getSupply_id();

            SupplierBean sb = sdao.getSupplier(supply_id);

            if(sb != null){
                affiliationName = SupplierUtil.label(sb.getSupply_name(), sb.getSupply_id());
                affiliationSupplyId = sb.getSupply_id();
            }
        }

    }else if(ub.getPermission() == 3){

        permissionName = "창고 관리자";
        affiliationName = "미등록";

        StorageManagerDAO smdao = StorageManagerDAO.getInstance();
        StorageManagerBean stmb = smdao.getStorageManager(user_id);

        if(stmb != null){

            storage_id = stmb.getStorage_id();

            StorageBean sb = stdao.getStorage(storage_id);

            if(sb != null){
                affiliationName = StorageUtil.label(sb.getStorage_name(), sb.getStorage_id());
                affiliationStorageId = sb.getStorage_id();
            }
        }

    }else{
        response.sendError(403);
        return;
    }

    // 활성 공급업체 및 창고 목록 조회
    ArrayList<SupplierBean> supplyList =sdao.getActiveSupplierList();

    ArrayList<StorageBean> storageList = stdao.getActiveStorageList();
%>

<%@ include file="/common/top.jsp" %>

<script src="<%=request.getContextPath()%>/assets/js/validation.js"></script>

<h2>사용자 권한 및 소속 변경</h2>

<form action="roleUpdatePro.jsp" method="post" novalidate onsubmit="return checkRoleForm(this);">

    <input type="hidden" name="user_id" value="<%=HtmlUtil.escape(user_id)%>">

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
            <th>현재 권한</th>
            <td><span class="role-label <%=RoleUtil.roleClass(ub.getPermission())%>"><%=RoleUtil.roleName(ub.getPermission())%></span></td>
        </tr>
        <tr>
            <th>현재 소속</th>
            <td><span class="<%=affiliationStorageId > 0 ? "storage-label " + StorageUtil.colorClass(affiliationStorageId) : (affiliationSupplyId > 0 ? "supplier-label " + SupplierUtil.colorClass(affiliationSupplyId) : "")%>"><%=HtmlUtil.escape(affiliationName)%></span></td>
        </tr>
        <tr>
            <th>변경할 권한</th>
            <td>
                <select name="permission" id="permission" onchange="changePermission()">
                    <option value="1"
                        <%=ub.getPermission()==1 ? "selected" : ""%>>
                        관리자
                    </option>
                    <option value="2"
                        <%=ub.getPermission()==2 ? "selected" : ""%>>
                        공급업체
                    </option>
                    <option value="3"
                        <%=ub.getPermission()==3 ? "selected" : ""%>>
                        창고 관리자
                    </option>
                </select>
            </td>
        </tr>
        <tr id="supplyRow" style="display:none;">
            <th>변경할 공급업체</th>
            <td>
                <select name="supply_id" id="supply_id" disabled>
                    <option value="">공급업체 선택</option>
                    <% for(SupplierBean sb : supplyList){ %>
                        <option value="<%=sb.getSupply_id()%>" <%=supply_id==sb.getSupply_id() ? "selected" : ""%>>
                            <%=HtmlUtil.escape(SupplierUtil.label(sb.getSupply_name(), sb.getSupply_id()))%>
                        </option>
                    <% } %>
                </select>
            </td>
        </tr>
        <tr id="storageRow" style="display:none;">
            <th>변경할 창고</th>
            <td>
                <select name="storage_id" id="storage_id" disabled>
                    <option value="">창고 선택</option>
                    <% for(StorageBean sb : storageList){ %>
                        <option value="<%=sb.getStorage_id()%>" <%=storage_id==sb.getStorage_id() ? "selected" : ""%>>
                            <%=HtmlUtil.escape(StorageUtil.label(sb.getStorage_name(), sb.getStorage_id()))%>
                        </option>
                    <% } %>
                </select>
            </td>
        </tr>

        <tr>
            <td colspan="2" style="text-align:center;">
                <button type="submit" class="btn">변경하기</button>

                <button type="reset" class="btn line" onclick="setTimeout(changePermission, 0);">초기화</button>

                <a href="roleList.jsp" class="btn line">취소</a>
            </td>
        </tr>
    </table>
</form>

<script type="text/javascript">

    function changePermission(){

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

        if(permission == "2"){

            supplyRow.style.display = "";
            supplyId.disabled = false;
            supplyId.required = true;

        }else if(permission == "3"){

            storageRow.style.display = "";
            storageId.disabled = false;
            storageId.required = true;
        }
    }

    function checkRoleForm(form){

        if(!optionCheck(form.permission, "권한")) return false;

        if(form.permission.value == "2"){

            if(!optionCheck(form.supply_id, "공급업체")) return false;

        }else if(form.permission.value == "3"){

            if(!optionCheck(form.storage_id, "담당 창고")) return false;
        }

        return confirm("사용자의 권한 및 소속을 변경하시겠습니까?");
    }

    changePermission();

</script>

<%@ include file="/common/bottom.jsp" %>