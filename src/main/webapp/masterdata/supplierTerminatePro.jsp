<%@page import="masterdata.dao.SupplierDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
	long supply_id=Long.parseLong(request.getParameter("supply_id"));

	SupplierDAO dao=SupplierDAO.getInstance();
	System.out.println("공급업체 번호 : "+supply_id);

	int cnt=dao.terminateSupplier(supply_id); 
	 String msg,url;

	    if(cnt>0){
	        msg="공급업체 계약 종료 성공";
	    }else{
	        msg="공급업체 계약 종료 실패";
	    }

	    url="supplierDetail.jsp?supply_id="+supply_id;
%>

<script type="text/javascript">
	 alert("<%=msg%>");
	 location.href="<%=url%>";
</script>