<%@page import="java.text.SimpleDateFormat"%>
<%@page import="masterdata.bean.SupplierBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="masterdata.dao.SupplierDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<h2 align="center">공급업체 목록</h2>
<%
	SupplierDAO dao=SupplierDAO.getInstance();
	ArrayList<SupplierBean> lists=dao.getAllSupplier();
	SimpleDateFormat sdf=new SimpleDateFormat("yyyy-MM-dd");
%>    
 
<h5 align="center">전체 공급업체 : <%=lists.size() %>개</h5>
<form name="myform" method="post" action="supplierTerminatePro.jsp">
    <table border="1" align="center" width="90%">
        <tr>
            <th>공급업체 번호</th>
            <th>공급업체명</th>
            <th>주소</th> 
            <th>전화번호</th>
            <th>E-MAIL</th>
            <th>계약 시작일</th>
            <th>계약 종료일</th>
            <th>계약 상태</th>
        </tr>
        <% if(lists.size()==0){ %>
            <tr>
                <td colspan="9" align="center">등록된 공급업체가 없습니다.</td>
            </tr>
        <% }else{
            for(SupplierBean sb : lists){ %>

            <tr align="center">
                <td><%=sb.getSupply_id()%></td>
                <td>
                    <a href="supplierDetail.jsp?supply_id=<%=sb.getSupply_id()%>">
                        <%=sb.getSupply_name()%>
                    </a>
                </td>
                <td><%=sb.getAddress()%></td>
                <td><%=sb.getPhone()%></td>
                <td><%=sb.getEmail()%></td>
               	<td><%=sb.getContract_start_at()==null ? "" : sdf.format(sb.getContract_start_at())%></td>
				<td><%=sb.getContract_end_at()==null ? "" : sdf.format(sb.getContract_end_at())%></td>
                <td><%=sb.getStatus()%></td>
               
            </tr>

        <%  }
        } %>

      
       
    </table>

    <input type="button" value="공급업체 등록" onclick="location.href='supplierForm.jsp'">
</form>
