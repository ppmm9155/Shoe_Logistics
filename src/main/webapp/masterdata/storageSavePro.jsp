<%@page import="masterdata.dao.StorageDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
	if(request.getParameter("check").equals("1")) {
	
	String phone = request.getParameter("phone1") + "-"+
    request.getParameter("phone2") + "-" +
	request.getParameter("phone3");
%>

<jsp:useBean id="storagebean" class = "masterdata.bean.StorageBean"/>
<jsp:setProperty property="*" name="storagebean"/>
<jsp:setProperty property="phone" name="storagebean" value="<%=phone %>"/>
<%

	StorageDAO storagedao = StorageDAO.getInstance();
	
	int cnt = storagedao.insertStorage(storagebean);
	
	if (cnt == 1) {
		response.sendRedirect("storageList.jsp");
	} else {
		%>
		
		<script type = "text/javascript">
			alert('입력되지 않았습니다');
			location.href = "storageForm.jsp";
		</script>
		<%
	}
	
} // insert
%>



