<%@page import="masterdata.dao.SupplierDAO"%>
<%@page import="java.sql.Timestamp"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<% request.setCharacterEncoding("UTF-8");%>
<jsp:useBean id="sb" class="masterdata.bean.SupplierBean"></jsp:useBean>
<jsp:setProperty property="supply_id" name="sb"/>
<jsp:setProperty property="supply_name" name="sb"/>
<jsp:setProperty property="address" name="sb"/>
<jsp:setProperty property="phone" name="sb"/>
<jsp:setProperty property="email" name="sb"/>
<%
	String start=request.getParameter("contract_start_at");
	String end=request.getParameter("contract_end_at");
   
	sb.setContract_start_at(Timestamp.valueOf(start+" 00:00:00"));
	
    if(!end.equals("")){
        sb.setContract_end_at(Timestamp.valueOf(end+" 00:00:00"));
    }


    SupplierDAO dao=SupplierDAO.getInstance();
    int cnt=dao.updateSupplier(sb);

    String msg,url;

    if(cnt>0){
        msg="공급업체 정보 수정 성공";
        url="supplierDetail.jsp?supply_id="+sb.getSupply_id();
    }else{
        msg="공급업체 정보 수정 실패";
        url="supplierUpdate.jsp?supply_id="+sb.getSupply_id();
    }
%>

<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script> 