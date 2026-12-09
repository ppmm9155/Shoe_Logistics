<%@ page import="java.util.ArrayList" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="common.AuthCheck" %>
<%@ page import="common.HtmlUtil" %>
<%@ page import="user.bean.UserBean" %>
<%@ page import="user.dao.UserDAO" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%
	request.setCharacterEncoding("UTF-8");
	
	String loginUserId = (String) session.getAttribute("user_id");

    if (loginUserId == null || loginUserId.isBlank()) {
        response.sendRedirect(request.getContextPath() + "/user/login.jsp");
        return;
    }

    if (!AuthCheck.hasPermission(loginUserId, 1)) {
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
    
    UserDAO dao = UserDAO.getInstance();
    ArrayList<UserBean> lists = dao.searchUser(keyword, permission, status);
%>
<%@ include file="/common/top.jsp" %>
<h2>사용자 목록</h2>
<form method="post" action="userList.jsp" class="toolbar">
	<input type="text" name="keyword" placeholder="아이디 / 이름 검색" value="<%= HtmlUtil.escape(keyword) %>" style="width:260px;">
	<select name="permission">
		<option value="" <%= "".equals(permission) ? "selected" : "" %>>전체 권한</option>
        <option value="1" <%= "1".equals(permission) ? "selected" : "" %>>관리자</option>
        <option value="2" <%= "2".equals(permission) ? "selected" : "" %>>공급업체</option>
        <option value="3" <%= "3".equals(permission) ? "selected" : "" %>>창고 관리자</option>
    </select>
	    <select name="status">
        <option value="" <%= "".equals(status) ? "selected" : "" %>>전체 상태</option>
        <option value="Y" <%= "Y".equals(status) ? "selected" : "" %>>정상 (Y)</option>
        <option value="N" <%= "N".equals(status) ? "selected" : "" %>>비활성 (N)</option>
    </select>
 	<button type="submit" class="btn line">검색</button>
 	<a href="userList.jsp" class="btn line">초기화</a>
	<a href="userForm.jsp" class="btn" style="margin-left: auto;">+ 사용자 등록</a></form>
<br>
조회된 사용자 <%= lists.size() %>명

<table border="1" width="900" align="center">
    <tr>
        <th>아이디</th>
        <th>권한</th>
        <th>계정 상태</th>
        <th>가입일</th>
        <th>마지막 로그인</th>
    </tr>
    <% if (lists.size() == 0) { %>
    <tr>
        <td colspan="5" align="center">조회된 사용자가 없습니다.</td>
    </tr>
    <% } else {
        for (UserBean ub : lists) { %>
    <tr>
        <td>
            <a href="<%= HtmlUtil.escape("userDetail.jsp?user_id="
                    + URLEncoder.encode(ub.getUser_id(), "UTF-8")) %>"><%= HtmlUtil.escape(ub.getUser_id()) %></a>
        </td>
        <td>
            <% if (ub.getPermission() == 1) { %>
                관리자
            <% } else if (ub.getPermission() == 2) { %>
                공급업체
            <% } else if (ub.getPermission() == 3) { %>
                창고 관리자
            <% } %>
        </td>
        <td><%= HtmlUtil.escape(ub.getStatus()) %></td>
        <td><%= ub.getCreated_at() %></td>
        <td><%= ub.getLast_login_at() %></td>
    </tr>
    <%  }
    } %>
</table>
<%@ include file="/common/bottom.jsp" %>