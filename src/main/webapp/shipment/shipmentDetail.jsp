<%@page import="common.DateUtil"%>
<%@page import="common.OrderStatusUtil"%>
<%@page import="common.ShipmentStatusUtil"%>
<%@ page import="common.SupplierUtil" %>
<%@ page import="common.StorageUtil" %>
<%@page import="common.AuthCheck"%>
<%@page import="common.HtmlUtil"%>
<%@page import="java.sql.Timestamp"%>
<%@page import="java.util.ArrayList"%>
<%@page import="shipment.dao.ShipmentDAO"%>
<%@page import="shipment.bean.ShipmentDetailBean"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%!String nv(Object o) {
		return o == null ? "-" : HtmlUtil.escape(o.toString());
	}

	String dt(Timestamp t) {
		return DateUtil.dateTime(t);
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
<div class="detail-container">

<%
if (lists.isEmpty()) {
%>
<p>배송 정보를 찾을 수 없습니다.</p>
<%
} else {
ShipmentDetailBean d = lists.get(0);
%>

<h2>배송 상세정보</h2>
<section class="detail-section">
<h3>배송 정보</h3>
<table class="detail-table" border="1">
	<tr>
		<th>배송번호</th>
		<td><%=d.getShipment_id()%></td>
		<th>배송 상태</th>
		<td><span class="badge <%=ShipmentStatusUtil.getStatusClass(d.getShipment_status())%>"><%=HtmlUtil.escape(ShipmentStatusUtil.getStatusName(d.getShipment_status()))%></span></td>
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
		<th>출고일</th>
		<td><%=dt(d.getShipped_at())%></td>
		<th>배송 완료일</th>
		<td><%=dt(d.getDelivered_at())%></td>
	</tr>
	<tr>
		<th>최근 조회일</th>
		<td><%=dt(d.getLast_checked_at())%></td>
		<th>API 상태</th>
		<td><%=nv(d.getApi_status())%></td>
	</tr>
	<tr>
		<th>취소일</th>
		<td colspan="3"><%=dt(d.getCancelled_at())%></td>
	</tr>
</table>
</section>

<section class="detail-section">
<h3>발주 정보</h3>
<table class="detail-table" border="1">
	<tr>
		<th>발주번호</th>
		<td><%=d.getPo_id()%></td>
		<th>발주 상태</th>
		<td><%=HtmlUtil.escape(OrderStatusUtil.getStatusName(d.getOrder_status()))%></td>
	</tr>
	<tr>
		<th>요청자</th>
		<td><%=nv(d.getRequest_user_id())%> (<%=nv(d.getRequest_user_name())%>)</td>
		<th>요청일</th>
		<td><%=dt(d.getRequested_at())%></td>
	</tr>
	<tr>
		<th>발주 수량</th>
		<td colspan="3"><%=String.format("%,d", d.getOrder_quantity())%>켤레</td>
	</tr>
</table>
</section>

<section class="detail-section">
<h3>상품 정보</h3>
<table class="detail-table" border="1">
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
</section>

<section class="detail-section">
<h3>공급업체 / 창고</h3>
<table class="detail-table" border="1">
	<tr>
		<th>공급업체</th>
		<td><span class="<%=permission == 3 ? "supplier-label " + SupplierUtil.colorClass(d.getSupply_id()) : ""%>"><%=HtmlUtil.escape(SupplierUtil.label(d.getSupply_name(), d.getSupply_id()))%></span></td>
		<th>담당 창고</th>
		<td><span class="<%=permission != 3 ? "storage-label " + StorageUtil.colorClass(d.getStorage_id()) : ""%>"><%=nv(StorageUtil.label(d.getStorage_name(), d.getStorage_id()))%></span></td>
	</tr>
</table>
</section>
<%
String st = d.getShipment_status();
String orderStatus = d.getOrder_status();
boolean shipped = "SHIPPED".equals(orderStatus);
boolean preparing = "PREPARING".equals(orderStatus);
ShipmentDAO shipdao = ShipmentDAO.getInstance();
ArrayList<shipment.bean.ShipmentBean> history = shipdao.selectShipmentHistory(d.getPo_id(), user_id);
boolean latest = !history.isEmpty()
        && history.get(history.size() - 1).getShipment_id() == d.getShipment_id();

// 발송은 소속 공급업체
if(latest && permission == 2 && preparing && "READY".equals(st)) {
%>
<form method="post" action="shipmentStatusPro.jsp" class="action-form">
    <input type="hidden" name="check" value="4">
    <input type="hidden" name="shipment_id" value="<%=d.getShipment_id()%>">
    <div class="action-buttons"><button type="submit" class="btn">배송 시작</button></div>
</form>
<%
}

// 수동 배송 완료·문제 변경 권한은 협의 전까지 관리자만 허용
if(latest && permission == 1 && shipped && "SHIPPING".equals(st)) {
%>
<form method="post" action="shipmentStatusPro.jsp" class="action-form">
    <input type="hidden" name="check" value="5">
    <input type="hidden" name="shipment_id" value="<%=d.getShipment_id()%>">
    <div class="action-buttons"><button type="submit" class="btn">배송 완료</button></div>
</form>
<%
}

if(latest && permission == 1
        && ((preparing && "READY".equals(st))
        || (shipped && ("SHIPPING".equals(st) || "PROBLEM".equals(st))))) {
%>
<form method="post" action="shipmentStatusPro.jsp" class="action-form">
    <input type="hidden" name="check" value="3">
    <input type="hidden" name="shipment_id" value="<%=d.getShipment_id()%>">
    <label>배송 취소 사유</label>
    <textarea name="reason" maxlength="200" required placeholder="처리 사유를 입력하세요."></textarea>
    <div class="action-buttons"><button type="submit" class="btn danger">배송 취소</button></div>
</form>
<%
}

if(latest && permission == 1 && shipped
        && ("SHIPPING".equals(st) || "DELIVERED".equals(st))) {
%>
<form method="post" action="shipmentStatusPro.jsp" class="action-form">
    <input type="hidden" name="check" value="6">
    <input type="hidden" name="shipment_id" value="<%=d.getShipment_id()%>">
    <label>배송 문제 사유</label>
    <textarea name="reason" maxlength="200" required placeholder="처리 사유를 입력하세요."></textarea>
    <div class="action-buttons"><button type="submit" class="btn danger">배송 문제</button></div>
</form>
<%
}

// 공급업체·창고 관리자는 담당 배송의 업무 문제 신고
if(latest && (permission == 2 || permission == 3) && shipped
        && ("SHIPPING".equals(st) || "DELIVERED".equals(st))) {
%>
<input type="button" class="btn danger" value="배송 문제 신고"
    onclick="location.href='issueForm.jsp?po_id=<%=d.getPo_id()%>&type=DELIVERY_PROBLEM'">
<%
}

// 기존 배송은 보존하고 관리자가 재배송 여부를 결정
if(latest && permission == 1
        && shipdao.canDecideRedelivery(d.getPo_id(), d.getShipment_id(), user_id)) {
%>
<form method="post" action="shipmentStatusPro.jsp" class="action-form">
    <input type="hidden" name="check" value="7">
    <input type="hidden" name="shipment_id" value="<%=d.getShipment_id()%>">
    <label>재배송 결정 사유 및 기존 물품 처리 확인 내용</label>
    <textarea name="reason" maxlength="200" required placeholder="처리 사유를 입력하세요."></textarea>
    <div class="action-buttons"><button type="submit" class="btn">재배송 결정</button></div>
</form>
<%
}
%>

<%
// 새 배송 등록 전 관리자만 재배송 결정 철회 가능
if(latest && permission == 1
        && shipdao.canWithdrawRedelivery(d.getPo_id(), d.getShipment_id(), user_id)) {
%>
<form method="post" action="shipmentStatusPro.jsp" class="action-form">
    <input type="hidden" name="check" value="8">
    <input type="hidden" name="shipment_id" value="<%=d.getShipment_id()%>">
    <label>재배송 철회 사유</label>
    <textarea name="reason" maxlength="200" required placeholder="처리 사유를 입력하세요."></textarea>
    <div class="action-buttons"><button type="submit" class="btn danger">재배송 결정 철회</button></div>
</form>
<%
}
%>

<section class="detail-section">
<h3>배송 이력</h3>
<table class="detail-history" border="1">
    <tr><th>배송번호</th><th>택배사</th><th>운송장 번호</th><th>배송 상태</th><th>취소일</th></tr>
    <% for(shipment.bean.ShipmentBean h : history) { %>
    <tr>
        <td><a href="shipmentDetail.jsp?shipment_id=<%=h.getShipment_id()%>"><%=h.getShipment_id()%></a></td>
        <td><%=nv(h.getCarrier_id())%></td>
        <td><%=nv(h.getTracking_number())%></td>
        <td><span class="badge <%=ShipmentStatusUtil.getStatusClass(h.getShipment_status())%>"><%=HtmlUtil.escape(ShipmentStatusUtil.getStatusName(h.getShipment_status()))%></span></td>
        <td><%=dt(h.getCancelled_at())%></td>
    </tr>
    <% } %>
</table>
</section>
<%
}
%>

<br>

<input type="button" class="btn line" value="목록으로"
	onclick="location.href='shipmentList.jsp'">

</div>
<%@ include file="/common/bottom.jsp"%>