<%@page import="shipment.bean.ShipmentBean"%>
<%@page import="java.sql.SQLException"%>
<%@page import="purchase.dao.PurchaseOrderDAO"%>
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

if(check.equals("1")) {
	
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
	
} else if(check.equals("2")) {
	%>
		<jsp:useBean id="shipbean2" class = "shipment.bean.ShipmentBean"/>
		
		<jsp:setProperty property="*" name="shipbean2"/>
		
		
	<%
	ShipmentDAO shipdao2 = ShipmentDAO.getInstance();
	 
	int cnt = shipdao2.resendShipment(shipbean2);
	//여기도 재 배송을 성공했을 때 상태를 변경하는 코드를 추가해야함
	if(cnt == 1) {
		
		response.sendRedirect("shipmentList.jsp");
	} else {
		%>
		<script type="text/javascript">
			alert('재배송 등록되지 않았습니다');
			location.href = 'shipmentForm.jsp';
		</script>
		<%
		response.sendRedirect("shipmentForm.jsp");
	}
	
} else {
	
	String shipment_id = request.getParameter("shipment_id");
	
	ShipmentDAO shipdao3 = ShipmentDAO.getInstance();
	
	int cnt3 = shipdao3.cancelShipment(shipment_id);
	
	if (cnt3 == 1 ) {
		response.sendRedirect("shipmentList.jsp");
	}else {
		%>
		<script type="text/javascript">
			alert('상품 취소가 되지 않았습니다');
			location.href = 'shipmentList.jsp';
		</script>
		<%
		response.sendRedirect("shipmentList.jsp");
	}
}

%>