<%@page import="masterdata.dao.SupplierDAO"%>
<%@page import="masterdata.bean.SupplierBean"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
	long supply_id=Long.parseLong(request.getParameter("supply_id"));
	SupplierDAO dao=SupplierDAO.getInstance();
	SupplierBean sb=dao.getSupplier(supply_id);
	
	 SimpleDateFormat sdf=new SimpleDateFormat("yyyy-MM-dd");
%>        

<h2 align="center">공급업체 정보 수정</h2>
<form method="post" name="myform" action="supplierUpdatePro.jsp">
	  	<input type="hidden" name="supply_id" value="<%=sb.getSupply_id()%>">
	<table border="1" align="center" width="500">
		<tr>
			<td align="center">공급업체 번호</td>
			<td><%=sb.getSupply_id() %></td>
		</tr>
		<tr>
			<td align="center">공급업체명</td>
			<td><input type="text" name="supply_name" value="<%=sb.getSupply_name() %>"></td>
		</tr>
		<tr>
			<td align="center">주소</td>
			<td><input type="text" name="address" value="<%=sb.getAddress() %>"></td>
		</tr>
		<tr>
			<td align="center">전화번호</td>
			<td><input type="text" name="phone" value="<%=sb.getPhone() %>"></td>
		</tr>
		<tr>
			<td align="center">E-MAIL</td>
			<td><input type="text" name="email" value="<%=sb.getEmail() %>"></td>
		</tr>
		<tr>
			<td align="center">계약 시작일</td>
			<td><input type="date" name="contract_start_at"
                value="<%=sb.getContract_start_at()==null ? "" : sdf.format(sb.getContract_start_at())%>">
            </td>
		</tr>
		<tr>
			<td align="center">계약 종료일</td>
			<td><input type="date" name="contract_end_at"
			   		value="<%=sb.getContract_end_at()==null ? "" : sdf.format(sb.getContract_end_at())%>">
			</td>
		</tr>
		  <tr>
            <td align="center">계약 상태</td>
            <td><%=sb.getStatus() %></td>
        </tr>
        <tr>
        	<td colspan="2" align="center">
        		<input type="submit" value="수정">
        		<input type="reset" value="초기화">
        	</td>
        </tr>
	</table>
</form>