<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="common.DBConnection" %>
<%@ page import="user.bean.*, user.dao.*" %>
<%
    request.setCharacterEncoding("UTF-8");

String targetId = request.getParameter("user_id");
if (targetId == null || targetId.trim().isEmpty()) {
    targetId = "admin"; // DB에 실제로 들어있는 user_id 값으로 변경
}

    UserBean user = new UserDAO().selectUser(targetId);
    UserDetailBean detail = new UserDetailDAO().selectUserDetail(targetId);

    if (user == null) {
        out.println("<script>alert('사용자 없음'); location.href='userList.jsp';</script>");
        return;
    }

    String orgInfo = "-";
    if (user.getPermission() == 2) {
        SupplyManagerBean sm = new SupplyManagerDAO().selectByUserId(targetId);
        if (sm != null) orgInfo = "공급업체 ID: " + sm.getSupply_id();
    } else if (user.getPermission() == 3) {
        StorageManagerBean stm = new StorageManagerDAO().selectByUserId(targetId);
        if (stm != null) orgInfo = "창고 ID: " + stm.getStorage_id();
    }

    boolean isActive = "Y".equals(user.getStatus());
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>사용자 상세</title>
<script>
    function changeStatus(st) {
        if (confirm("상태를 변경하시겠습니까?")) {
            document.statusForm.status.value = st;
            document.statusForm.submit();
        }
    }
</script>
</head>
<body>
    <h2>사용자 상세 정보</h2>
    <table border="1">
        <tr><th>아이디</th><td><%= user.getUser_id() %></td></tr>
        <tr><th>상태</th><td><%= user.getStatus() %></td></tr>
        <tr><th>권한</th><td><%= user.getPermission() %></td></tr>
        <tr><th>소속</th><td><%= orgInfo %></td></tr>
        <tr><th>이름</th><td><%= detail != null ? detail.getName() : "-" %></td></tr>
        <tr><th>이메일</th><td><%= detail != null ? detail.getEmail() : "-" %></td></tr>
        <tr><th>전화번호</th><td><%= detail != null ? detail.getPhone() : "-" %></td></tr>
        <tr><th>등록일</th><td><%= user.getCreated_at() %></td></tr>
        <tr><th>최근 로그인</th><td><%= user.getLast_login_at() %></td></tr>
    </table>

    <form name="statusForm" action="userDeactivatePro.jsp" method="post">
        <input type="hidden" name="user_id" value="<%= user.getUser_id() %>">
        <input type="hidden" name="status" value="">
    </form>

    <br>
    <a href="userForm.jsp?user_id=<%= user.getUser_id() %>"><button type="button">수정</button></a>
    <% if (isActive) { %>
        <button type="button" onclick="changeStatus('N')">비활성화</button>
    <% } else { %>
        <button type="button" onclick="changeStatus('Y')">재활성화</button>
    <% } %>
    <a href="userList.jsp"><button type="button">목록</button></a>
</body>
</html>