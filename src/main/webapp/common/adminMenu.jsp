<%@page import="common.AuthCheck"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
	String user_id=(String)session.getAttribute("user_id");
	
	if(user_id==null){
		response.sendRedirect(request.getContextPath()+"/user/login.jsp");
		return;
 	}
	if(!AuthCheck.hasPermission(user_id,1)){ %>
<script type="text/javascript">
	alert("관리자만 접근할 수 있습니다.");
	location.href="<%=request.getContextPath()%>/commom/dashboard.jsp";
</script>    
<% return;
}%>

<h2 align="center"> 관리자 메인화면</h2>
<table border="1" align="center" width="600">
	<tr>
		<td align="center" colspan="2">관리자님 환영합니다.</td>
	</tr>
	<tr>
		<td align="center" height="100">
			<input type="button" value="사용자 관리" onclick="location.href='<%= request.getContextPath()%>/user/userList.jsp'">
		</td>
		<td align="center">
			<input type="button" value="공급업체 관리" onclick="location.href='<%=request.getContextPath()%>/masterdata/supplierList.jsp'">
		</td>
	</tr>
	<tr>
		<td align="center" height="100">
			<input type="button" value="창고업체 관리" onclick="location.href='<%=request.getContextPath()%>/masterdata/storageList.jsp'">
		</td>
		<td align="center">
			<input type="button" value="상품 관리" onclick="location.href='<%=request.getContextPath()%>/masterdata/productList.jsp'">
		</td>
	</tr>
	<tr>
		<td align="center" colspan="2" height="50">
			<form action="<%= request.getContextPath()%>/user/logout.jsp" method="post" onsubmit="return confirm('로그아웃 하시겠습니까?')">
				<input type="submit" value="로그아웃">
			</form>
		</td>
	</tr>
</table>