<%@page import="java.sql.Connection"%>
<%@page import="common.DBConnection"%>
<%@page import="shipment.bean.ShipmentBean"%>
<%@page import="java.sql.SQLException"%>
<%@page import="shipment.dao.ShipmentDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!--
발송, 수동 배송 상태 변경, 배송 취소 및 재배송 결정
사용 권한 발송은 소속 공급업체 / 취소·재배송 결정은 관리자 / 수동 완료·문제 상태 변경 권한은 협의 중
-->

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

request.setCharacterEncoding("UTF-8");

String check = request.getParameter("check");

ShipmentDAO shipdao = ShipmentDAO.getInstance();

if("1".equals(check)) {//배송 준비

	%>

	<jsp:useBean id="shipbean" class = "shipment.bean.ShipmentBean"/>

	<jsp:setProperty property="*" name="shipbean"/>

	<%

	boolean checkTrans = false;

	try {
		shipdao.registerShipment(shipbean);
		checkTrans = true;
	} catch (SQLException e) {
		e.printStackTrace();
	}

	if(checkTrans) {
		response.sendRedirect("shipmentList.jsp");
	} else {
		%>
		<script type = "text/javascript">
		alert('배송 등록되지 않았습니다');
		location.href = 'shipmentForm.jsp';
		</script>
		<%
	}

} else if("2".equals(check)) {//재배송
	%>
		<jsp:useBean id="shipbean2" class = "shipment.bean.ShipmentBean"/>

		<jsp:setProperty property="*" name="shipbean2"/>

	<%
	boolean checkTrans = false;

	try {
		shipdao.resendShipmentTrans(shipbean2);
		checkTrans = true;
	} catch (SQLException e) {
		e.printStackTrace();
	}

	if(checkTrans) {
		response.sendRedirect("shipmentList.jsp");
	} else {
		%>
		<script type = "text/javascript">
		alert('재배송 등록되지 않았습니다');
		location.href = 'shipmentForm.jsp';
		</script>
		<%
	}

} else if("3".equals(check)){//배송 취소 (+ 발주 CANCELLED)

	String shipment_id = request.getParameter("shipment_id");
	String userId = (String) session.getAttribute("user_id");

	boolean checkTrans = false;

	try {
		shipdao.cancelShipmentTrans(shipment_id,userId);
		checkTrans = true;
	} catch (SQLException e) {
		e.printStackTrace();
	}

	if (checkTrans) {
		response.sendRedirect("shipmentList.jsp");
	} else {
		%>
		<script type="text/javascript">
			alert('배송 취소가 되지 않았습니다. 배송·발주 상태를 확인하세요.');
			location.href = 'shipmentList.jsp';
		</script>
		<%
	}

} else if("4".equals(check)){ //배송 시작 (+ 발주 SHIPPED)

	String shipment_id = request.getParameter("shipment_id");

	boolean checkTrans = false;

	try {
		shipdao.shipmentShippingTrans(shipment_id);
		checkTrans = true;
	} catch (SQLException e) {
		e.printStackTrace();
	}

	if(checkTrans) {
		response.sendRedirect("shipmentList.jsp");
	} else {
		%>
		<script type="text/javascript">
			alert('배송을 시작할 수 없습니다. 배송·발주 상태를 확인하세요.');
			history.back();
		</script>
	<%
	}

} else if("5".equals(check)) { //배송 완료

	String shipment_id = request.getParameter("shipment_id");

	int cnt5 = 0;

	try (Connection conn = DBConnection.getInstance().getConnection()) {
		cnt5 = shipdao.shipmentDeliver(conn, shipment_id);
	} catch (SQLException e) {
		e.printStackTrace();
	}

	if(cnt5 == 1) {
		response.sendRedirect("shipmentList.jsp");
	} else {
		%>
		<script type="text/javascript">
			alert('배송 완료 처리할 수 없습니다. 배송 중 상태인지 확인하세요.');
			history.back();
		</script>
	<%
	}

} else if("6".equals(check)) { // 배송 문제 (shipping / delivered -> problem)

	String shipment_id = request.getParameter("shipment_id");

	int cnt6 = 0;

	try (Connection conn = DBConnection.getInstance().getConnection()) {
		cnt6 = shipdao.shipmentProblem(conn, shipment_id);
	} catch (SQLException e) {
		e.printStackTrace();
	}

	if(cnt6 == 1) {
		response.sendRedirect("shipmentList.jsp");
	} else {
		%>
		<script type="text/javascript">
			alert('배송 문제로 변경할 수 없습니다. 배송 중 또는 배송 완료 상태인지 확인하세요.');
			history.back();
		</script>
	<%
	}

} else {
	response.sendRedirect("shipmentList.jsp");
}

%>