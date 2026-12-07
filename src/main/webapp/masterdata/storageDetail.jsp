<%@page import="common.AuthCheck"%>
<%@page import="common.HtmlUtil"%>
<%@page import="inventory.bean.InventoryBean"%>
<%@page import="inventory.dao.InventoryDAO"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="masterdata.bean.StorageBean"%>
<%@page import="masterdata.dao.StorageDAO"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ include file="/common/top.jsp" %>
<%
	// 상세 조회 전에 로그인과 관리자 권한 확인
	String loginUserId = (String) session.getAttribute("user_id");
	if (loginUserId == null || loginUserId.isBlank()) {
		response.sendRedirect(request.getContextPath() + "/user/login.jsp");
		return;
	}
	if (!AuthCheck.hasPermission(loginUserId, 1)) {
		response.sendError(403);
		return;
	}

	long storageId;
	try {
		storageId = Long.parseLong(request.getParameter("storage_id"));
	} catch (NumberFormatException e) {
		response.sendError(400);
		return;
	}
	if (storageId <= 0) {
		response.sendError(400);
		return;
	}

	// 전달받은 창고 번호로 DB에서 창고 정보 조회
	StorageBean storage = StorageDAO.getInstance().getStorage(storageId);
	if (storage == null) {
		response.sendError(404);
		return;
	}

	String storage_id = Long.toString(storageId);

	StorageManagerDAO smanager = StorageManagerDAO.getInstance();
	String managers = smanager.getStorageManagerByStorage_id(storage_id);

	InventoryDAO invendao = InventoryDAO.getInstance();
	ArrayList<InventoryBean> lists = invendao.selectInvenByStorage(storage_id);

	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
%>

<h2><%=HtmlUtil.escape(storage.getStorage_name())%> 상세보기</h2>

<form name="storage_detail">
	<table border="1">
		<tr>
			<td>창고 담당자</td>
			<td colspan="4"><%=HtmlUtil.escape(managers)%></td>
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
			<td><%=HtmlUtil.escape(invenbean.getProduct_name())%></td>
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
<%@ include file="/common/bottom.jsp" %>