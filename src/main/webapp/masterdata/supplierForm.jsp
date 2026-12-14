<%@page import="common.AuthCheck"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    String msg = null;
    String url = null;

    // 로그인과 관리자 권한을 확인하고 안내할 화면을 정함
    String loginUserId = (String) session.getAttribute("user_id");
    if (loginUserId == null || loginUserId.isBlank()) {
        msg = "로그인이 필요합니다.";
        url = "../user/login.jsp";
    } else if (!AuthCheck.hasPermission(loginUserId, 1)) {
        msg = "관리자만 이용할 수 있습니다.";
        url = "../common/dashboard.jsp";
    }

    if (msg == null) {
%>
<%@ include file="/common/top.jsp" %>
<h2 align="center">공급업체 등록</h2>

<form method="post" action="supplierSavePro.jsp">
	<table border="1" width="500" align="center"> 
		<tr>
			<td align="center">공급업체명 <span class="required-mark" aria-hidden="true">*</span></td>
			<td><input type="text" name="supply_name"></td>
		</tr>
		<tr>
			<td align="center">주소 <span class="required-mark" aria-hidden="true">*</span></td>
			<td><input type="text" name="address"></td>
		</tr>
		<tr>
			<td align="center">전화번호 <span class="required-mark" aria-hidden="true">*</span></td>
			<td><input type="text" name="phone"></td>
		</tr>
		<tr>
			<td align="center">E-MAIL</td>
			<td><input type="text" name="email"></td>
		</tr>
		<tr>
			<td align="center">계약 시작일 <span class="required-mark" aria-hidden="true">*</span></td>
			<td><input type="date" name="contract_start_at"></td>
		</tr>
		<tr>
			<td align="center">계약 종료일</td>
			<td><input type="date" name="contract_end_at"></td>
		</tr>
		<tr>
			<td colspan="2" align="center">
				<input type="submit" class="btn" value="등록">
				<input type="reset" class="btn line" value="초기화">
				 <input type="button" class="btn line" value="목록" onclick="location.href='supplierList.jsp'">
			</td>
		</tr>
	</table>
</form>
<%@ include file="/common/bottom.jsp" %>
<% } else { %>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<% } %>
