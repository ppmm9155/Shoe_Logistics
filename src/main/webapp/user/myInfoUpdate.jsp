<%@page import="java.util.ArrayList"%>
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
	//로그인 여부 확인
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
    
    if(!"Y".equals(ub.getStatus())){
        response.sendError(403);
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
    }else{
        response.sendError(403);
        return;
    }

    String statusName = "정상";
	
    ArrayList<SupplierBean> supLists=new ArrayList<SupplierBean>();
    ArrayList<StorageBean> stoLists=new ArrayList<StorageBean>();
    
    long supply_id=0;
    long storage_id=0;
    
    // 소속 정보 조회

    if(ub.getPermission() == 2) {

    	 SupplyManagerDAO smdao=SupplyManagerDAO.getInstance();
    	    SupplyManagerBean smb=smdao.getSupplyManager(loginUserId);

    	    if(smb!=null){
    	        supply_id=smb.getSupply_id();
    	    }

    	    SupplierDAO sdao=SupplierDAO.getInstance();
    	    supLists=sdao.getActiveSupplierList();
    }

    else if(ub.getPermission() == 3) {

        StorageManagerDAO smdao = StorageManagerDAO.getInstance();
        StorageManagerBean stmb = smdao.getStorageManager(loginUserId);

        if(stmb!=null){
            storage_id=stmb.getStorage_id();
        }

        StorageDAO sdao=StorageDAO.getInstance();
        stoLists=sdao.getActiveStorageList();
    }
%>
<%@ include file="/common/top.jsp" %>
<h2 align="center">내 정보 수정</h2>

<form action="myInfoUpdatePro.jsp" method="post">

<table border="1" cellpadding="10" cellspacing="0">

    <tr>
        <th>아이디</th>
        <td><%=HtmlUtil.escape(ub.getUser_id())%></td>
    </tr>

    <tr>
        <th>이름</th>
        <td><input type="text" name="name" value="<%=HtmlUtil.escape(udb.getName())%>"></td>
    </tr>

    <tr>
        <th>이메일</th>
        <td><input type="text" name="email" value="<%= udb.getEmail()==null ? "":HtmlUtil.escape(udb.getEmail())%>"></td>
    </tr>

    <tr>
        <th>전화번호</th>
        <td><input type="text" name="phone" value="<%= udb.getPhone()==null ? "":HtmlUtil.escape(udb.getPhone())%>"></td>
    </tr>

    <tr>
        <th>권한</th>
        <td><%=permissionName%></td>
    </tr>

    <tr>
        <th>소속</th>
        <td>
        	<% if(ub.getPermission()==2){ %>
        		<select name="supply_id" required>
        			<option value="">공급업체 선택</option>
        			<%for(SupplierBean sb:supLists) {%>
        			<option value="<%= sb.getSupply_id()%>"
        				<%=supply_id==sb.getSupply_id() ? "selected" :"" %>>
        				<%=HtmlUtil.escape(sb.getSupply_name()) %>	
        			</option>
        	<%} %>
        		</select>
        		
        	<%}else if(ub.getPermission()==3){ %>
        		<select name="storage_id" required>
        			<option value="">창고 선택</option>
        			<%for(StorageBean sb:stoLists) {%>
        			<option value="<%= sb.getStorage_id()%>"
        				<%=storage_id==sb.getStorage_id() ? "selected" :"" %>>
        				<%=HtmlUtil.escape(sb.getStorage_name()) %>	
        			</option>
        	<%} %>
        		</select>
			<%}else{ %>
			-
			<%} %>
        </td>
    </tr>

    <tr>
        <th>계정 상태</th>
        <td><%=statusName%></td>
    </tr>

    <tr>
        <th>가입일</th>
        <td><%=ub.getCreated_at()%></td>
    </tr>
	    <tr>
        <td colspan="2" style="text-align:center;">
			<input type="submit" value="정보 수정" >
			<input type="reset" value="초기화">
			<input type="button" value="취소" onclick="location.href='myInfo.jsp'">
        </td>
    </tr>
</table>
</form>

<%@ include file="/common/bottom.jsp" %>
