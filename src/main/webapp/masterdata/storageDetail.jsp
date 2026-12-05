<%@page import="inventory.bean.InventoryBean"%>
<%@page import="inventory.dao.InventoryDAO"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
	String storage_id = request.getParameter("storage_id");
	String storage_name = request.getParameter("storage_name");

	StorageManagerDAO smanager = StorageManagerDAO.getInstance();
	String managers = smanager.getStorageManagerByStorage_id(storage_id);

	InventoryDAO invendao = InventoryDAO.getInstance();
	ArrayList<InventoryBean> lists = invendao.selectInvenByStorage(storage_id);

	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
%>

<h2><%=storage_name%> 상세보기</h2>

<form name="storage_detail">
	<table border="1">
		<tr>
			<td>창고 담당자</td>
			<td colspan="4"><%=managers%></td>
		</tr>

		<tr>
			<th>상품번호</th>
			<th>상품명</th>
			<th>재고수량</th>
			<th>안전재고</th>
			<th>최종수정일</th>
		</tr>

	<%
		if (lists.size() == 0) {
	%>
		<tr>
			<td colspan="5" align="center">등록된 재고가 없습니다.</td>
		</tr>
	<%
		} else {
			for (InventoryBean invenbean : lists) {
				boolean lowStock = invenbean.getQuantity() < invenbean.getSafety_stock();
	%>
		<tr>
			<td><%=invenbean.getProduct_id()%></td>
			<td><%=invenbean.getProduct_name()%></td>
			<td <%= lowStock ? "style='color:red; font-weight:bold;'" : "" %>>
				<%=invenbean.getQuantity()%>
				<% if (lowStock) {  //나중에 발주 만들면 수정하는 걸로...rip%>
					<input type="button" value="발주하기">
						<% } %>
			</td>
			<td><%=invenbean.getSafety_stock()%></td>
			<td>
				<%=invenbean.getUpdated_at() != null ?
				sdf.format(invenbean.getUpdated_at()) : "-"%>
			</td>
		</tr>
	<%
			}
		}
	%>
	</table>
</form>
