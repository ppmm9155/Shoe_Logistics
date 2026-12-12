<%@page import="user.bean.UserBean"%>
<%@page import="user.dao.UserDAO"%>
<%@page import="purchase.bean.PurchaseOrderBean"%>
<%@page import="purchase.dao.PurchaseOrderDAO"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="shipment.bean.ShipmentBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="shipment.dao.ShipmentDAO"%>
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


ShipmentDAO shipdao = ShipmentDAO.getInstance();
ArrayList<ShipmentBean> lists = shipdao.resendShow();

UserDAO userdao = UserDAO.getInstance();
ArrayList<UserBean> lists2 = userdao.showSupplier();

PurchaseOrderDAO purchasedao = PurchaseOrderDAO.getInstance();
ArrayList<PurchaseOrderBean> lists3 = purchasedao.selectNotShipment(user_id);

SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
%>

<%@ include file="/common/top.jsp"%>

<!-- ===================== 신규 배송 ===================== -->
<div id="insertBox" >
	<h3>신규 배송</h3>

	<form name="insertShipment" method="post"
		action="shipmentSavePro.jsp"
		onsubmit="return checkInsert(this)">
		<input type="hidden" value="1" name="check">
		<table>
			<tr>
				<td>발주번호</td>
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
				<td>택배사</td>
				<td><input type="text" name="carrier_id"></td>
			</tr>

			<tr>
				<td>운송장 번호</td>
				<td><input type="text" name="tracking_number"></td>
			</tr>

			<tr>
				<td>등록자</td>
				<td>
				</td>
			</tr>

			<tr>
				<td colspan="2" align="center">
					<input type="submit" value="배송 등록">
				</td>

			</tr>
		</table>
	</form>
</div>

<!-- ===================== 재배송 ===================== -->
<div id="resendBox" style="display: none;">
	<h3>재 배송</h3>

	<form name="resendShipment" method="post"
		action="shipmentStatusPro.jsp" onsubmit="return checkResend(this)">
		<input type="hidden" name="shipment_id" id="r_shipment_id">
		<input type="hidden" value="2" name="check">

		<table>
			<tr>
				<td>문제 배송 선택</td>
				<td>
					<select id="resendSelect" onchange="fillResend(this)">
						<option value="">-- 선택하세요 --</option>
						<%
						for (ShipmentBean sb : lists) {
							String carrier = sb.getCarrier_id() == null ? "" : sb.getCarrier_id();
							String tracking = sb.getTracking_number() == null ? "" : sb.getTracking_number();
							String created = sb.getCreated_at() == null ? "" : sdf.format(sb.getCreated_at());
						%>
						<option value="<%=sb.getShipment_id()%>"
							data-po="<%=sb.getPo_id()%>"
							data-carrier="<%=carrier%>"
							data-tracking="<%=tracking%>"
							data-registered="<%=sb.getRegistered_by()%>"
							data-created="<%=created%>">
							배송 #<%=sb.getShipment_id()%> (발주 <%=sb.getPo_id()%>)
						</option>
						<%
						}
						%>
					</select>
					<% if (lists.isEmpty()) { %>
						<span>재배송할 문제 건이 없습니다.</span>
					<% } %>
				</td>
			</tr>

			<tr>
				<td>발주번호</td>
				<td><input type="text" name="po_id" id="r_po_id" readonly></td>
			</tr>

			<tr>
				<td>택배사</td>
				<td><input type="text" name="carrier_id" id="r_carrier_id"></td>
			</tr>

			<tr>
				<td>기존 운송장 번호</td>
				<td><input type="text" id="r_old_tracking" readonly></td>
			</tr>

			<tr>
				<td>새 운송장 번호</td>
				<td><input type="text" name="tracking_number" id="r_tracking_number"></td>
			</tr>

			<tr>
				<td>등록자</td>
				<td>
					<select name="registered_by" id="r_registered_by">
						<option value="">-- 담당자 선택 --</option>
						<%
						for (UserBean ub : lists2) {
						%>
						<option value="<%=ub.getUser_id()%>"><%=ub.getUser_id()%></option>
						<%
						}
						%>
					</select>
				</td>
			</tr>

			<tr>
				<td>기존 등록일</td>
				<td><input type="date" id="r_created_at" readonly></td>
			</tr>

			<tr>
				<td colspan="2" align="center">
					<input type="submit" value="재배송 등록">
				</td>
			</tr>
		</table>
	</form>
</div>

<input type="button" value="신규 배송" onclick="insertShip()">
<input type="button" value="재배송" onclick="updateShipByResend()">

<script src="<%=request.getContextPath()%>/assets/js/validation.js"></script>

<script type="text/javascript">

	function insertShip() {
		document.getElementById('insertBox').style.display = 'block';
		document.getElementById('resendBox').style.display = 'none';
	}

	function updateShipByResend() {
		document.getElementById('insertBox').style.display = 'none';
		document.getElementById('resendBox').style.display = 'block';
	}


	function fillResend(sel) {
		var opt = sel.options[sel.selectedIndex];

		if (sel.value === "") {
			document.getElementById('r_shipment_id').value = "";
			document.getElementById('r_po_id').value = "";
			document.getElementById('r_carrier_id').value = "";
			document.getElementById('r_old_tracking').value = "";
			document.getElementById('r_tracking_number').value = "";
			document.getElementById('r_registered_by').value = "";
			document.getElementById('r_created_at').value = "";
			return;
		}

		document.getElementById('r_shipment_id').value = sel.value;
		document.getElementById('r_po_id').value = opt.dataset.po;
		document.getElementById('r_carrier_id').value = opt.dataset.carrier;
		document.getElementById('r_old_tracking').value = opt.dataset.tracking;
		document.getElementById('r_tracking_number').value = ""; 
		document.getElementById('r_registered_by').value = opt.dataset.registered;
		document.getElementById('r_created_at').value = opt.dataset.created;
	}


	/* function checkInsert(f) {
		if (!optionCheck(f.po_id, '발주번호')) return false;

		if (!checkRequired(f.carrier_id, '택배사')) return false;
		if (!checkMaxLength(f.carrier_id, '택배사', 100)) return false;

		if (!checkRequired(f.tracking_number, '운송장 번호')) return false;
		if (!checkNumber(f.tracking_number, '운송장 번호')) return false;
		if (!checkMaxLength(f.tracking_number, '운송장 번호', 100)) return false;

		if (!optionCheck(f.registered_by, '등록자')) return false;

		return true;
	} */


	function checkResend(f) {
		if (!optionCheck(document.getElementById('resendSelect'), '문제 배송')) return false;

		if (!checkRequired(f.carrier_id, '택배사')) return false;
		if (!checkMaxLength(f.carrier_id, '택배사', 100)) return false;

		if (!checkRequired(f.tracking_number, '새 운송장 번호')) return false;
		if (!checkNumber(f.tracking_number, '새 운송장 번호')) return false;
		if (!checkMaxLength(f.tracking_number, '새 운송장 번호', 100)) return false;


		var oldTracking = document.getElementById('r_old_tracking').value;
		if (f.tracking_number.value.trim() == oldTracking) {
			alert('새 운송장 번호는 기존 운송장 번호와 달라야 합니다');
			f.tracking_number.focus();
			return false;
		}

		if (!optionCheck(f.registered_by, '등록자')) return false;

		return true;
	}
</script>

<%@ include file="/common/bottom.jsp"%>