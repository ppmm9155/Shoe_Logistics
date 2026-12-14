<%@page import="purchase.bean.PurchaseOrderBean"%>
<%@page import="purchase.dao.PurchaseOrderDAO"%>
<%@page import="java.util.ArrayList"%>
<%@page import="common.AuthCheck"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!-- PREPARING 발주의 신규 배송·재배송 등록 화면 사용 권한은 소속 공급업체 -->

<!-- create table shipments (
    shipment_id number(10) primary key,
    po_id number(10) not null
        references purchase_orders(po_id),
    carrier_id varchar2(100),
    tracking_number varchar2(100),
    shipment_status varchar2(20) default 'READY' not null
        check (shipment_status in
            ('READY', 'SHIPPING', 'DELIVERED', 'PROBLEM', 'CANCELLED')),
    registered_by varchar2(15) not null
        references users(user_id),
    created_at date default sysdate not null,
    shipped_at date,
    delivered_at date,
    last_checked_at date,
    api_status varchar2(100),
    cancelled_at date,
    unique (carrier_id, tracking_number)
); -->

<%
//로그인 사용자 확인
String user_id = (String) session.getAttribute("user_id");

if (user_id == null || user_id.isBlank()) {
 response.sendRedirect("../user/login.jsp");
 return;
}

//공급업체 권한 검사
if (!AuthCheck.hasPermission(user_id, 2)) {
 response.sendError(403);
 return;
}


PurchaseOrderDAO purchasedao = PurchaseOrderDAO.getInstance();
ArrayList<PurchaseOrderBean> lists3 = purchasedao.selectNotShipment(user_id);

%>

<%@ include file="/common/top.jsp"%>

<!-- ===================== 신규 배송 ===================== -->
<!-- 관리자 결정으로 PREPARING이 된 재배송도 등록 가능 -->
<div id="insertBox" >
	<h3>신규 배송·재배송 등록</h3>

	<form name="insertShipment" method="post"
		action="shipmentSavePro.jsp"
		onsubmit="return checkInsert(this)">
		<table>
			<tr>
				<td>발주번호 <span class="required-mark" aria-hidden="true">*</span></td>
				<td>
					<select name="po_id">
						<option value="">-- 발주 선택 --</option>
						<%
						for (PurchaseOrderBean pb : lists3) {
						%>
						<option value="<%=pb.getPo_id()%>">발주 #<%=pb.getPo_id()%></option>
						<%
						}
						%>
					</select>
					<% if (lists3.isEmpty()) { %>
						<span>배송 등록할 발주가 없습니다.</span>
					<% } %>
				</td>
			</tr>

			<tr>
				<td>택배사 <span class="required-mark" aria-hidden="true">*</span></td>
				<td><input type="text" name="carrier_id" maxlength="100" required></td>
			</tr>

			<tr>
				<td>운송장 번호 <span class="required-mark" aria-hidden="true">*</span></td>
				<td><input type="text" name="tracking_number" maxlength="100" required></td>
			</tr>


			<tr>
				<td colspan="2" align="center">
					<input type="submit" class="btn" value="배송 등록">
				</td>

			</tr>
		</table>
	</form>
</div>

<!-- 재배송: 관리자 결정 후 신규 배송과 동일하게 등록 -->

<script src="<%=request.getContextPath()%>/assets/js/validation.js"></script>

<script type="text/javascript">

	function checkInsert(f) {
		if (!optionCheck(f.po_id, '발주번호')) return false;

		if (!checkRequired(f.carrier_id, '택배사')) return false;
		if (!checkMaxLength(f.carrier_id, '택배사', 100)) return false;

		if (!checkRequired(f.tracking_number, '운송장 번호')) return false;
		if (!checkNumber(f.tracking_number, '운송장 번호')) return false;
		if (!checkMaxLength(f.tracking_number, '운송장 번호', 100)) return false;

		return true;
	}
</script>

<%@ include file="/common/bottom.jsp"%>