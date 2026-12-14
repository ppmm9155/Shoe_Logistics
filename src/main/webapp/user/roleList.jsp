<%@ page import="common.RoleUtil" %>
<%@ page import="common.Paging" %>
<%@ page import="common.SupplierUtil" %>
<%@ page import="common.StorageUtil" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="common.AuthCheck" %>
<%@ page import="common.HtmlUtil" %>
<%@ page import="user.bean.UserBean" %>
<%@ page import="user.bean.UserDetailBean" %>
<%@ page import="user.bean.SupplyManagerBean" %>
<%@ page import="user.bean.StorageManagerBean" %>
<%@ page import="user.dao.UserDAO" %>
<%@ page import="user.dao.UserDetailDAO" %>
<%@ page import="user.dao.SupplyManagerDAO" %>
<%@ page import="user.dao.StorageManagerDAO" %>
<%@ page import="masterdata.bean.SupplierBean" %>
<%@ page import="masterdata.bean.StorageBean" %>
<%@ page import="masterdata.dao.SupplierDAO" %>
<%@ page import="masterdata.dao.StorageDAO" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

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

    // 검색 조건 받기
    String keyword = request.getParameter("keyword");
    String permission = request.getParameter("permission");
    String status = request.getParameter("status");

    if(keyword == null) keyword = "";
    if(permission == null) permission = "";
    if(status == null) status = "";

    // DAO 객체 생성
    UserDAO udao = UserDAO.getInstance();
    UserDetailDAO uddao = UserDetailDAO.getInstance();
    SupplyManagerDAO smdao = SupplyManagerDAO.getInstance();
    StorageManagerDAO stmdao = StorageManagerDAO.getInstance();
    SupplierDAO sdao = SupplierDAO.getInstance();
    StorageDAO stdao = StorageDAO.getInstance();

    // 사용자 검색
    int count = udao.getUserCount(keyword, permission, status);
    Paging rolePaging = new Paging(request.getParameter("pageNum"), count);
    ArrayList<UserBean> lists = count < 0 ? null :
        udao.searchUser(keyword, permission, status,
            rolePaging.getStartRow(), rolePaging.getEndRow());

    boolean queryError = lists == null;
    if(queryError){
        lists = new ArrayList<UserBean>();
    }else{
        request.setAttribute("paging", rolePaging);
    }

    request.setAttribute("pageTitle", "권한 및 소속 관리");
%>

<%@ include file="/common/top.jsp" %>

<h2>사용자 권한 및 소속 관리</h2>

<p>사용자의 권한과 소속을 변경할 수 있습니다.</p>

<form method="get" action="roleList.jsp" class="toolbar">

    <input type="text" name="keyword" placeholder="아이디 / 이름 검색" value="<%=HtmlUtil.escape(keyword)%>" style="width:260px;">

    <select name="permission">
        <option value="" <%="".equals(permission) ? "selected" : ""%>> 전체 권한 </option>
        <option value="1" <%="1".equals(permission) ? "selected" : ""%>> 관리자 </option>
        <option value="2" <%="2".equals(permission) ? "selected" : ""%>> 공급업체 </option>
        <option value="3" <%="3".equals(permission) ? "selected" : ""%>> 창고 관리자 </option>
    </select>

    <select name="status">
        <option value="" <%="".equals(status) ? "selected" : ""%>> 전체 상태 </option>
        <option value="Y" <%="Y".equals(status) ? "selected" : ""%>> 정상 (Y) </option>
        <option value="N" <%="N".equals(status) ? "selected" : ""%>> 비활성 (N) </option>
    </select>
    <button type="submit" class="btn line">검색</button>
    <a href="roleList.jsp" class="btn line">초기화</a>

</form>

<br>

조회된 사용자 <%=queryError ? 0 : count%>명

<table>
    <tr>
        <th>아이디</th>
        <th>이름</th>
        <th>현재 권한</th>
        <th>현재 소속</th>
        <th>계정 상태</th>
        <th>관리</th>
    </tr>

    <% if(lists.size() == 0){ %>
    <tr>
        <td colspan="6" align="center">
            <%=queryError ? "사용자 목록 조회 중 오류가 발생했습니다." : "조회된 사용자가 없습니다."%>
        </td>
    </tr>

    <%
    }else{

        for(UserBean ub : lists){
            String userName = "미등록";
            String affiliation = "-";
            long affiliationStorageId = 0;
            long affiliationSupplyId = 0;

            // 사용자 이름 조회
            UserDetailBean udb = uddao.getUserDetail(ub.getUser_id());

            if(udb != null){
                userName = udb.getName();
            }

            // 공급업체
            if(ub.getPermission() == 2){
                affiliation = "미등록";

                SupplyManagerBean smb = smdao.getSupplyManager(ub.getUser_id());
                if(smb != null){
                    SupplierBean sb = sdao.getSupplier(smb.getSupply_id());

                    if(sb != null){
                        affiliation = SupplierUtil.label(sb.getSupply_name(), sb.getSupply_id());
                        affiliationSupplyId = sb.getSupply_id();
                    }
                }

            // 창고 관리자
            }else if(ub.getPermission() == 3){
                affiliation = "미등록";

                StorageManagerBean stmb = stmdao.getStorageManager(ub.getUser_id());

                if(stmb != null){
                    StorageBean sb = stdao.getStorage(stmb.getStorage_id());

                    if(sb != null){
                        affiliation = StorageUtil.label(sb.getStorage_name(), sb.getStorage_id());
                        affiliationStorageId = sb.getStorage_id();
                    }
                }
            }
    %>

    <tr>
        <td><%=HtmlUtil.escape(ub.getUser_id())%></td>
        <td><%=HtmlUtil.escape(userName)%></td>
        <td><span class="role-label <%=RoleUtil.roleClass(ub.getPermission())%>"><%=RoleUtil.roleName(ub.getPermission())%></span></td>
        <td><span class="<%=affiliationStorageId > 0 ? "storage-label " + StorageUtil.colorClass(affiliationStorageId) : (affiliationSupplyId > 0 ? "supplier-label " + SupplierUtil.colorClass(affiliationSupplyId) : "")%>"><%=HtmlUtil.escape(affiliation)%></span></td>
        <td><span class="badge <%="Y".equals(ub.getStatus()) ? "ok" : "no"%>"><%="Y".equals(ub.getStatus()) ? "활성" : "비활성"%></span></td>
        <td align="center">
            <% if(loginUserId.equals(ub.getUser_id())){ %>
                본인 계정
            <% }else if("N".equals(ub.getStatus())){ %>
                변경 불가
            <% }else{ %>
            <form action="roleForm.jsp" method="get">
                <input type="hidden" name="user_id" value="<%=HtmlUtil.escape(ub.getUser_id())%>">
                <button type="submit" class="btn">권한 변경</button>
            </form>
            <% } %>
        </td>
    </tr>

    <%
        }
    }
    %>

</table>

<jsp:include page="/common/paging.jsp" />

<%@ include file="/common/bottom.jsp" %>