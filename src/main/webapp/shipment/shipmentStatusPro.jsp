<%@page import="common.AuthCheck"%>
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

// POST 방식 및 로그인 검사
if(!"POST".equals(request.getMethod())) {
    response.sendError(405);
    return;
}

String user_id = (String) session.getAttribute("user_id");
if(user_id == null || user_id.isBlank()) {
    response.sendRedirect("../user/login.jsp");
    return;
}

String check = request.getParameter("check");
String shipment_id = request.getParameter("shipment_id");
String reason = request.getParameter("reason");

// 기존 등록·재배송 덮어쓰기 경로 차단
if(!"3".equals(check) && !"4".equals(check) && !"5".equals(check)
        && !"6".equals(check) && !"7".equals(check) && !"8".equals(check)) {
    response.sendError(400);
    return;
}

// 발송은 공급업체, 그 외는 관리자 (수동 변경 권한 협의 전 임시 제한)
int requiredPermission = "4".equals(check) ? 2 : 1;
if(!AuthCheck.hasPermission(user_id, requiredPermission)) {
    response.sendError(403);
    return;
}

try {
    long id = Long.parseLong(shipment_id);
    if(id <= 0) throw new NumberFormatException();
    shipment_id = String.valueOf(id);
} catch(NumberFormatException e) {
    response.sendError(400);
    return;
}

ShipmentDAO shipdao = ShipmentDAO.getInstance();

try {
    // 배송 시작 (+ 발주 SHIPPED), 배송 완료, 배송 문제, 배송 취소 및 재배송 결정
    shipdao.changeShipmentStatus(shipment_id, user_id, check, reason);
    response.sendRedirect("shipmentDetail.jsp?shipment_id=" + shipment_id);
    return;
} catch(SQLException e) {
    application.log("배송 상태 변경 실패", e);
%>
<script type="text/javascript">
    alert("배송 처리에 실패했습니다. 권한, 배송·발주 상태 및 업무 조건을 확인하세요.");
    location.href = "shipmentDetail.jsp?shipment_id=<%=shipment_id%>";
</script>
<%
}
%>