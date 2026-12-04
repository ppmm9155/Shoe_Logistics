<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*"%>
<%@ page import="common.DBConnection"%>
<%@ page import="user.bean.*, user.dao.*"%>
<%
    request.setCharacterEncoding("UTF-8");

    String editUserId = request.getParameter("user_id");
    boolean isEdit = (editUserId != null && !editUserId.trim().equals(""));

    UserBean user = null;
    UserDetailBean detail = null;
    long currentSupplyId = 0;
    long currentStorageId = 0;

    if (isEdit) {
        user = new UserDAO().selectUser(editUserId);
        detail = new UserDetailDAO().selectUserDetail(editUserId);

        if (user == null) {
            out.println("<script>alert('존재하지 않는 사용자입니다.'); history.back();</script>");
            return;
        }

        if (user.getPermission() == 2) {
            SupplyManagerBean sm = new SupplyManagerDAO().selectByUserId(editUserId);
            if (sm != null) currentSupplyId = sm.getSupply_id();
        } else if (user.getPermission() == 3) {
            StorageManagerBean stm = new StorageManagerDAO().selectByUserId(editUserId);
            if (stm != null) currentStorageId = stm.getStorage_id();
        }
    }

    List<String[]> supplierList = new ArrayList<>();
    List<String[]> storageList = new ArrayList<>();

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        conn = DBConnection.getInstance().getConnection();

        pstmt = conn.prepareStatement("SELECT supply_id, supply_name FROM suppliers WHERE status = 'ACTIVE' ORDER BY supply_id");
        rs = pstmt.executeQuery();
        while (rs.next()) {
            supplierList.add(new String[]{ String.valueOf(rs.getLong("supply_id")), rs.getString("supply_name") });
        }
        rs.close();
        pstmt.close();

        pstmt = conn.prepareStatement("SELECT storage_id, storage_name FROM storage WHERE status = 'Y' ORDER BY storage_id");
        rs = pstmt.executeQuery();
        while (rs.next()) {
            storageList.add(new String[]{ String.valueOf(rs.getLong("storage_id")), rs.getString("storage_name") });
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (SQLException e) {}
        try { if (pstmt != null) pstmt.close(); } catch (SQLException e) {}
        try { if (conn != null) conn.close(); } catch (SQLException e) {}
    }

    int selectedPerm = isEdit ? user.getPermission() : 1;
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title><%= isEdit ? "사용자 수정" : "사용자 등록" %></title>
<script>
    function toggleOrgRow() {
        var perm = document.getElementById("permission").value;
        document.getElementById("supplyRow").style.display = (perm === "2") ? "" : "none";
        document.getElementById("storageRow").style.display = (perm === "3") ? "" : "none";
    }

    function validateForm() {
        var f = document.userForm;
        var isEdit = <%= isEdit %>;
        if (!isEdit && f.user_id.value.trim() === "") { alert("아이디 입력"); return false; }
        if (!isEdit && f.user_pw.value.trim() === "") { alert("비밀번호 입력"); return false; }
        if (f.name.value.trim() === "") { alert("이름 입력"); return false; }
        if (f.email.value.trim() === "") { alert("이메일 입력"); return false; }
        if (f.phone.value.trim() === "") { alert("전화번호 입력"); return false; }
        if (f.permission.value === "2" && f.supply_id.value === "") { alert("공급업체 선택"); return false; }
        if (f.permission.value === "3" && f.storage_id.value === "") { alert("창고 선택"); return false; }
        return true;
    }

    window.onload = toggleOrgRow;
</script>
</head>
<body>
	<h2><%= isEdit ? "사용자 정보 수정" : "신규 사용자 등록" %></h2>
	<form name="userForm" action="userSavePro.jsp" method="post"
		onsubmit="return validateForm();">
		<input type="hidden" name="mode"
			value="<%= isEdit ? "update" : "insert" %>">
		<table border="1">
			<tr>
				<th>아이디</th>
				<td><input type="text" name="user_id"
					value="<%= isEdit ? user.getUser_id() : "" %>"
					<%= isEdit ? "readonly" : "" %>></td>
			</tr>
			<tr>
				<th>비밀번호</th>
				<td><input type="password" name="user_pw"
					placeholder="<%= isEdit ? "변경 시에만 입력" : "" %>"></td>
			</tr>
			<tr>
				<th>권한</th>
				<td><select name="permission" id="permission"
					onchange="toggleOrgRow()" <%= isEdit ? "disabled" : "" %>>
						<option value="1" <%= selectedPerm == 1 ? "selected" : "" %>>1
							- 관리자</option>
						<option value="2" <%= selectedPerm == 2 ? "selected" : "" %>>2
							- 공급업체</option>
						<option value="3" <%= selectedPerm == 3 ? "selected" : "" %>>3
							- 창고 관리자</option>
				</select> <% if (isEdit) { %><input type="hidden" name="permission"
					value="<%= selectedPerm %>">
					<% } %></td>
			</tr>
			<tr id="supplyRow" style="display: none;">
				<th>공급업체</th>
				<td><select name="supply_id" <%= isEdit ? "disabled" : "" %>>
						<option value="">-- 선택 --</option>
						<% for (String[] s : supplierList) { %>
						<option value="<%= s[0] %>"
							<%= String.valueOf(currentSupplyId).equals(s[0]) ? "selected" : "" %>><%= s[1] %></option>
						<% } %>
				</select> <% if (isEdit) { %><input type="hidden" name="supply_id"
					value="<%= currentSupplyId %>">
					<% } %></td>
			</tr>
			<tr id="storageRow" style="display: none;">
				<th>담당 창고</th>
				<td><select name="storage_id" <%= isEdit ? "disabled" : "" %>>
						<option value="">-- 선택 --</option>
						<% for (String[] st : storageList) { %>
						<option value="<%= st[0] %>"
							<%= String.valueOf(currentStorageId).equals(st[0]) ? "selected" : "" %>><%= st[1] %></option>
						<% } %>
				</select> <% if (isEdit) { %><input type="hidden" name="storage_id"
					value="<%= currentStorageId %>">
					<% } %></td>
			</tr>
			<tr>
				<th>이름</th>
				<td><input type="text" name="name"
					value="<%= (isEdit && detail != null) ? detail.getName() : "" %>"></td>
			</tr>
			<tr>
				<th>이메일</th>
				<td><input type="email" name="email"
					value="<%= (isEdit && detail != null) ? detail.getEmail() : "" %>"></td>
			</tr>
			<tr>
				<th>전화번호</th>
				<td><input type="text" name="phone"
					value="<%= (isEdit && detail != null) ? detail.getPhone() : "" %>"></td>
			</tr>
			</table>
		<br>
		<button type="submit"><%= isEdit ? "수정" : "등록" %></button>
		<button type="button" onclick="history.back();">취소</button>
	</form>
</body>
</html>