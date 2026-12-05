<%@page import="java.text.SimpleDateFormat"%>
<%@page import="masterdata.bean.SupplierBean"%>
<%@page import="masterdata.dao.SupplierDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    
<%
	long supply_id=Long.parseLong(request.getParameter("supply_id"));
	SupplierDAO dao=SupplierDAO.getInstance();
	SupplierBean sb=dao.getSupplier(supply_id);
	
	 SimpleDateFormat sdf=new SimpleDateFormat("yyyy-MM-dd");
%>    
<script type="text/javascript">
	function terminate(){
		if(confirm("계약을 종료하시겠습니까?")){
			 document.myform.action="supplierTerminatePro.jsp";
	         document.myform.submit();
		}
	}
	
	function activate(){
		 if(confirm("계약을 다시 활성화하시겠습니까?")){
	            document.myform.action="supplierActivatePro.jsp";
	            document.myform.submit();
	        }
	}
</script>    

<h2 align="center">공급업체 상세정보</h2>
<form name="myform" method="post">
<table border="1" align="center" width="500">
<input type="hidden" name="supply_id" value="<%=sb.getSupply_id()%>">
	    <tr>
            <th>공급업체 번호</th>
            <td><%=sb.getSupply_id()%></td>
        </tr>
        <tr>
            <th>공급업체명</th>
            <td><%=sb.getSupply_name()%></td>
        </tr>
        <tr>
            <th>주소</th>
            <td><%=sb.getAddress()%></td>
        </tr>
        <tr>
            <th>전화번호</th>
            <td><%=sb.getPhone()%></td>
        </tr>
        <tr>
            <th>E-MAIL</th>
            <td><%=sb.getEmail()==null ? "" : sb.getEmail()%></td>
        </tr>
        <tr>
            <th>계약 시작일</th>
            <td><%=sb.getContract_start_at()==null ? "" : sdf.format(sb.getContract_start_at())%></td>
        </tr>
        <tr>
            <th>계약 종료일</th>
            <td><%=sb.getContract_end_at()==null ? "" : sdf.format(sb.getContract_end_at())%></td>
        </tr>
        <tr>
            <th>계약 상태</th>
            <td>
                <% if(sb.getStatus().equals("ACTIVE")){ %>
                    계약 중
                <% }else{ %>
                    계약 종료
                <% } %>
            </td>
        </tr>
        
        <tr>
        	<td colspan="2" align="center">
        		<input type="button" value="정보수정" onclick="location.href='supplierUpdate.jsp?supply_id=<%=supply_id%>'">
        		  <% if(sb.getStatus().equals("ACTIVE")){ %>
                    <input type="button" value="계약 종료" onclick="terminate()">
                <% }else{ %>
                    <input type="button" value="계약 활성화" onclick="activate()">
                <% } %>
                <input type="button" value="목록" onclick="location.href='supplierList.jsp'">
        	</td>
        </tr>
</table>
</form>