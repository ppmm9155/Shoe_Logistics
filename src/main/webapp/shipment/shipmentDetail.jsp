<%@page import="common.AuthCheck"%>
<%@page import="common.HtmlUtil"%>
<%@page import="java.sql.Timestamp"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="shipment.dao.ShipmentDAO"%>
<%@page import="shipment.bean.ShipmentDetailBean"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%!String nv(Object o) {
		return o == null ? "-" : HtmlUtil.escape(o.toString());
	}

	String dt(Timestamp t) {
		return t == null ? "-" : new SimpleDateFormat("yyyy-MM-dd HH:mm").format(t);
	}%>

<%
String user_id = (String) session.getAttribute("user_id");
if(user_id == null || user_id.isBlank()) {
    response.sendRedirect("../user/login.jsp");
    return;
}

int permission = 0;
for(int i = 1; i <= 3; i++) {
    if(AuthCheck.hasPermission(user_id, i)) {
        permission = i;
        break;
    }
}
if(permission == 0) {
    response.sendError(403);
    return;
}

String shipment_id = request.getParameter("shipment_id");
try {
    if(Long.parseLong(shipment_id) <= 0) {
        throw new NumberFormatException();
    }
} catch(NumberFormatException e) {
    response.sendError(400);
    return;
}

// 소속 배송만 조회
ArrayList<ShipmentDetailBean> lists = ShipmentDAO.getInstance().selectDetail(shipment_id, user_id);
if(lists.isEmpty()) {
    response.sendError(404);
    return;
}
%>

<%@ include file="/common/top.jsp"%>

<%
if (lists.isEmpty()) {
%>
<p>배송 정보를 찾을 수 없습니다.</p>
<%
} else {
ShipmentDetailBean d = lists.get(0);
%>

<h3>배송 정보</h3>
<table border="1">
	<tr>
		<th>배송번호</th>
		<td><%=d.getShipment_id()%></td>
		<th>배송 상태</th>
		<td><%=d.getShipment_status()%></td>
	</tr>
	<tr>
		<th>택배사</th>
		<td><%=nv(d.getCarrier_id())%></td>
		<th>운송장 번호</th>
		<td><%=nv(d.getTracking_number())%></td>
	</tr>
	<tr>
		<th>등록자</th>
		<td><%=nv(d.getRegistered_by())%></td>
		<th>등록일</th>
		<td><%=dt(d.getCreated_at())%></td>
	</tr>
	<tr>
		<th>발송일</th>
		<td><%=dt(d.getShipped_at())%></td>
		<th>도착일</th>
		<td><%=dt(d.getDelivered_at())%></td>
	</tr>
</table>

<h3>발주 정보</h3>
<table border="1">
	<tr>
		<th>발주번호</th>
		<td><%=d.getPo_id()%></td>
		<th>발주 상태</th>
		<td><%=d.getOrder_status()%></td>
	</tr>
	<tr>
		<th>요청자</th>
		<td><%=nv(d.getRequest_user_id())%> (<%=nv(d.getRequest_user_name())%>)</td>
		<th>요청일</th>
		<td><%=dt(d.getRequested_at())%></td>
	</tr>
	<tr>
		<th>발주 수량</th>
		<td colspan="3"><%=d.getOrder_quantity()%></td>
	</tr>
</table>

<h3>상품 정보</h3>
<table border="1">
	<tr>
		<th>상품명</th>
		<td><%=nv(d.getProduct_name())%></td>
		<th>SKU</th>
		<td><%=nv(d.getSku_code())%></td>
	</tr>
	<tr>
		<th>브랜드 / 모델</th>
		<td><%=nv(d.getBrand())%> / <%=nv(d.getModel_code())%></td>
		<th>사이즈 / 색상</th>
		<td><%=d.getShoe_size()%>mm / <%=nv(d.getColor())%></td>
	</tr>
</table>

<h3>공급업체 / 창고</h3>
<table border="1">
	<tr>
		<th>공급업체</th>
		<td><%=nv(d.getSupply_name())%></td>
		<th>담당 창고</th>
		<td><%=nv(d.getStorage_name())%></td>
	</tr>
</table>
<%
String st = d.getShipment_status();

if ("READY".equals(st)) {
%>
<input type="button" value="배송 시작"
	onclick="location.href='shipmentStatusPro.jsp?check=4&shipment_id=<%=d.getShipment_id()%>'">
<%
}

if ("SHIPPING".equals(st)) {
%>
<input type="button" value="배송 완료"
	onclick="location.href='shipmentStatusPro.jsp?check=5&shipment_id=<%=d.getShipment_id()%>'">
<%
}

if ("READY".equals(st) || "SHIPPING".equals(st) || "PROBLEM".equals(st)) {
%>
<input type="button" value="배송 취소"
	onclick="location.href='shipmentStatusPro.jsp?check=3&shipment_id=<%=d.getShipment_id()%>'">
<%
}
%>
<% if ("SHIPPING".equals(st) || "DELIVERED".equals(st)) { %>
	<input type="button" value="배송 문제" onclick="location.href='shipmentStatusPro.jsp?check=6&shipment_id=<%=d.getShipment_id()%>'">
<% } %>
<%
}
%>

<br>

<input type="button" value="목록으로"
	onclick="location.href='shipmentList.jsp'">

<%@ include file="/common/bottom.jsp"%>