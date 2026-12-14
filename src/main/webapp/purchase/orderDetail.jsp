<%@page import="common.DateUtil"%>
<%@page import="common.OrderStatusUtil"%>
<%@ page import="common.SupplierUtil" %>
<%@ page import="common.StorageUtil" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="common.AuthCheck"%>
<%@ page import="common.HtmlUtil"%>
<%@ page import="purchase.bean.PurchaseOrderBean"%>
<%@ page import="purchase.dao.PurchaseOrderDAO"%>
<%@ page import="masterdata.bean.ProductBean"%>
<%@ page import="masterdata.bean.SupplierBean"%>
<%@ page import="masterdata.bean.StorageBean"%>
<%@ page import="masterdata.dao.ProductDAO"%>
<%@ page import="masterdata.dao.SupplierDAO"%>
<%@ page import="masterdata.dao.StorageDAO"%>

<%
request.setCharacterEncoding("UTF-8");

String loginUserId = (String)session.getAttribute("user_id"); 
int permission = 0;
String msg = null;
String url = "orderList.jsp";

// 로그인 및 권한 확인
if(loginUserId == null || loginUserId.trim().equals("")) {
    msg = "로그인이 필요합니다.";
    url = request.getContextPath() + "/user/login.jsp";
} else if(AuthCheck.hasPermission(loginUserId, 1)) {
    permission = 1;
} else if(AuthCheck.hasPermission(loginUserId, 2)) {
    permission = 2;
} else if(AuthCheck.hasPermission(loginUserId, 3)) {
    permission = 3;
} else {
    msg = "발주 상세정보를 조회할 권한이 없습니다.";
    url = request.getContextPath() + "/common/dashboard.jsp";
}

// 발주번호 확인
long poId = 0;
try {
    poId = Long.parseLong(request.getParameter("po_id"));
} catch(Exception e) {
    poId = 0;
}
if(msg == null && poId <= 0) {
    msg = "발주 번호를 확인해 주세요.";
}

PurchaseOrderBean order = null;
ProductBean product = null;
SupplierBean supplier = null;
StorageBean storage = null;
PurchaseOrderDAO orderDAO = PurchaseOrderDAO.getInstance();

// 발주 상세 조회
if(msg == null) {
    order = orderDAO.getOrderDetail(poId, loginUserId);
    if(order == null) {
        msg = "발주 내역이 없거나 조회 권한이 없습니다.";
    } else {
        product = ProductDAO.getInstance().getProduct(order.getProduct_id());
        supplier = SupplierDAO.getInstance().getSupplier(order.getSupply_id());
        storage = StorageDAO.getInstance().getStorage(order.getStorage_id());

        if(product == null) {
            msg = "발주에 연결된 상품 정보를 찾을 수 없습니다.";
        }
    }
}

if(msg == null) {
    String status = order.getOrder_status();

    // 배송 및 업무 문제 상태 조회 (버튼 노출 조건과 서버 UPDATE 조건 통일)
    boolean hasActiveShipment = orderDAO.hasActiveShipment(poId);
    boolean hasCancelledShipment = orderDAO.hasCancelledShipment(poId);
    boolean hasOpenIssue = orderDAO.hasOpenIssue(poId);
    boolean hasShippedHistory = orderDAO.hasShippedHistory(poId);

    boolean canEditQuantity =
        permission == 3 && "REQUESTED".equals(status);

    boolean canApprove =
        permission == 1 && "REQUESTED".equals(status);

    boolean canPrepare =
        permission == 2 && "APPROVED".equals(status);

    // 공급 불가 거절 & 발송 전 취소: 둘 다 유효(미취소) 배송이 없을 때만 허용
    boolean canSupplierReject =
        permission == 2 &&
        ("APPROVED".equals(status) || "PREPARING".equals(status)) &&
        !hasActiveShipment && !hasShippedHistory;

    boolean canCancel =
        permission == 1 &&
        ("REQUESTED".equals(status) || "APPROVED".equals(status) || "PREPARING".equals(status)) &&
        !hasActiveShipment && !hasShippedHistory;

    // 발송 후 발주 종료: SHIPPED 상태 + 취소된 배송 기록 실제 존재 + 유효 배송 없음 + 미해결 문제 없음
    boolean canClose =
        permission == 1 &&
        ("SHIPPED".equals(status) || "PREPARING".equals(status)) &&
        hasShippedHistory && hasCancelledShipment &&
        !hasActiveShipment &&
        !hasOpenIssue &&
        !orderDAO.hasPendingRedelivery(poId);

    // 납품 일정 변경
    boolean canUpdateExpected =
        permission == 1 &&
        ("APPROVED".equals(status) || "PREPARING".equals(status) || "SHIPPED".equals(status));
%>
<%@ include file="/common/top.jsp" %>
<div class="detail-container">
	<h2>발주 상세정보</h2>
	<div class="detail-section">
		<table class="detail-table" border="1">
			<tbody>
				<tr>
					<th>발주번호</th>
					<td><%=order.getPo_id()%></td>
					<th>발주 상태</th>
					<td><span class="badge <%=OrderStatusUtil.getStatusClass(status)%>"><%=HtmlUtil.escape(OrderStatusUtil.getStatusName(status))%></span></td>
				</tr>
				<tr>
					<th>상품명</th>
					<td><%=HtmlUtil.escape(product.getProduct_name())%></td>
					<th>SKU</th>
					<td><%=HtmlUtil.escape(product.getSku_code())%></td>
				</tr>
				<tr>
					<th>브랜드 / 모델</th>
					<td><%=HtmlUtil.escape(product.getBrand())%> / <%=HtmlUtil.escape(product.getModel_code())%></td>
					<th>사이즈 / 색상</th>
					<td><%=product.getShoe_size()%>mm / <%=HtmlUtil.escape(product.getColor())%></td>
				</tr>
				<tr>
					<th>공급업체</th>
					<td><span class="<%=permission == 3 ? "supplier-label " + SupplierUtil.colorClass(order.getSupply_id()) : ""%>"><%=HtmlUtil.escape(SupplierUtil.label(supplier != null ? supplier.getSupply_name() : "공급업체", order.getSupply_id()))%></span></td>
					<th>담당 창고</th>
					<td><span class="<%=permission != 3 ? "storage-label " + StorageUtil.colorClass(order.getStorage_id()) : ""%>"><%=HtmlUtil.escape(StorageUtil.label(storage != null ? storage.getStorage_name() : "창고", order.getStorage_id()))%></span></td>
				</tr>
				<tr>
					<th>발주 수량</th>
					<td><%=String.format("%,d", order.getOrder_quantity())%>켤레</td>
					<th>발주 당시 단가</th>
					<td><%=order.getOrder_unit_price() != null ? String.format("%,d원", order.getOrder_unit_price()) : "미정"%></td>
				</tr>
				<tr>
					<th>요청자</th>
					<td><%=HtmlUtil.escape(order.getRequest_user_id())%></td>
					<th>요청일</th>
					<td><%=DateUtil.dateTime(order.getRequested_at())%></td>
				</tr>
				<tr>
					<th>승인자</th>
					<td><%=order.getApprove_user_id() != null ? HtmlUtil.escape(order.getApprove_user_id()) : "-"%></td>
					<th>승인일</th>
					<td><%=DateUtil.dateTime(order.getApproved_at())%></td>
				</tr>
				<tr>
					<th>납품 예정일</th>
					<td colspan="3"><%=order.getExpected_at() != null ? DateUtil.date(order.getExpected_at()) : "미정"%></td>
				</tr>
				<tr>
					<th>처리 사유</th>
					<td colspan="3"><%=order.getDecision_reason() != null ? HtmlUtil.escape(order.getDecision_reason()) : "-"%></td>
				</tr>
			</tbody>
		</table>
	</div>

	<h3 class="action-section">발주 업무 처리</h3>

	<% if(canEditQuantity) { %>
	<p>
		<a class="btn" href="orderForm.jsp?mode=update&amp;po_id=<%=order.getPo_id()%>">
			발주 수량 수정
		</a>
	</p>
	<% } %>

	<% if(canApprove) { %>
	<form method="post" action="orderStatusPro.jsp" class="action-form">
		<input type="hidden" name="action" value="APPROVE">
		<input type="hidden" name="po_id" value="<%=order.getPo_id()%>">
		<label>납품 예정일 *</label>
		<input type="date" name="expected_at" required>
		<div class="action-buttons"><button type="submit" class="btn">발주 승인</button></div>
	</form>

	<form method="post" action="orderStatusPro.jsp" class="action-form">
		<input type="hidden" name="action" value="REJECT">
		<input type="hidden" name="po_id" value="<%=order.getPo_id()%>">
		<label>반려 사유 *</label>
		<textarea name="decision_reason" rows="3" maxlength="500" required placeholder="처리 사유를 입력하세요."></textarea>
		<div class="action-buttons"><button type="submit" class="btn danger">발주 반려</button></div>
	</form>
	<% } %>
	
	<% if(canPrepare) { %>
	<form method="post" action="orderStatusPro.jsp" class="action-form">
		<input type="hidden" name="action" value="PREPARE">
		<input type="hidden" name="po_id" value="<%=order.getPo_id()%>">
		<p>해당 발주 상품의 준비를 시작할 수 있습니다.</p>
		<div class="action-buttons"><button type="submit" class="btn">상품 준비 시작</button></div>
	</form>
	<% } %>

	<% if(canSupplierReject) { %>
	<form method="post" action="orderStatusPro.jsp" class="action-form">
		<input type="hidden" name="action" value="SUPPLIER_REJECT">
		<input type="hidden" name="po_id" value="<%=order.getPo_id()%>">
		<label>공급 불가 사유 *</label>
		<textarea name="decision_reason" rows="3" maxlength="500" required placeholder="처리 사유를 입력하세요."></textarea>
		<div class="action-buttons"><button type="submit" class="btn danger">공급 불가 거절</button></div>
	</form>
	<% } else if(permission == 2 && ("APPROVED".equals(status) || "PREPARING".equals(status)) && (hasActiveShipment || hasShippedHistory)) { %>
	<p class="detail-notice">유효 배송 또는 발송 이력이 있어 공급 불가 거절을 할 수 없습니다.</p>
	<% } %>

	<% if(canUpdateExpected) { %>
	<form method="post" action="orderStatusPro.jsp" class="action-form">
		<input type="hidden" name="action" value="UPDATE_EXPECTED">
		<input type="hidden" name="po_id" value="<%=order.getPo_id()%>">
		<label>변경할 납품 예정일 *</label>
		<input type="date" name="expected_at"
			value="<%=order.getExpected_at() != null ? DateUtil.date(order.getExpected_at()) : ""%>"
			required>
		<div class="action-buttons"><button type="submit" class="btn">납품 예정일 변경</button></div>
	</form>
	<% } %>

	<% if(canCancel) { %>
	<form method="post" action="orderStatusPro.jsp" class="action-form">
		<input type="hidden" name="action" value="CANCEL">
		<input type="hidden" name="po_id" value="<%=order.getPo_id()%>">
		<label>발주 취소 사유 (발송 전) *</label>
		<textarea name="decision_reason" rows="3" maxlength="500" required placeholder="처리 사유를 입력하세요."></textarea>
		<div class="action-buttons"><button type="submit" class="btn danger">발주 취소</button></div>
	</form>
	<% } else if(permission == 1 && ("REQUESTED".equals(status) || "APPROVED".equals(status) || "PREPARING".equals(status)) && hasActiveShipment) { %>
	<p class="detail-notice">유효 배송 또는 발송 이력이 있어 발송 전 발주 취소를 할 수 없습니다.</p>
	<% } %>

	<% if(canClose) { %>
	<form method="post" action="orderStatusPro.jsp" class="action-form">
		<input type="hidden" name="action" value="CLOSE">
		<input type="hidden" name="po_id" value="<%=order.getPo_id()%>">
		<label>발주 종료 사유 (발송 후) *</label>
		<textarea name="decision_reason" rows="3" maxlength="500" required placeholder="처리 사유를 입력하세요."></textarea>
		<div class="action-buttons"><button type="submit" class="btn danger">발주 종료</button></div>
	</form>
	<% } else if(permission == 1 && ("SHIPPED".equals(status) || ("PREPARING".equals(status) && hasShippedHistory))) { %>
	<p class="detail-notice">
		발송 후 발주 종료는 <strong>기존 배송이 모두 취소(CANCELLED)</strong>되고 <strong>미해결 업무 문제가 없을 때</strong>만 가능합니다.
	</p>
	<% } %>

	<% if(!canEditQuantity && !canApprove
        && !canPrepare && !canSupplierReject
        && !canUpdateExpected && !canCancel && !canClose) { %>
	<p>현재 발주 상태에서는 이 화면에서 추가로 실행할 수 있는 업무가 없습니다.</p>
	<% } %>

	<p>
		<a href="orderList.jsp" class="btn line">발주 목록</a>
	</p>
</div>
<%@ include file="/common/bottom.jsp" %>
<%
} else {
%>
<script>
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<%
}
%>