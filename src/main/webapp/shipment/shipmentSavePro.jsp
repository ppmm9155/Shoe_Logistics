
<%@page import="common.AuthCheck"%>
<%@page import="java.sql.SQLException"%>
<%@page import="shipment.bean.ShipmentBean"%>
<%@page import="shipment.dao.ShipmentDAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    // POST 방식 검사
    if (!"POST".equals(request.getMethod())) {
        response.sendError(405);
        return;
    }

    // 로그인 검사
    String user_id =
            (String) session.getAttribute("user_id");

    if (user_id == null || user_id.isBlank()) {
        response.sendRedirect("../user/login.jsp");
        return;
    }

    // 공급업체 권한 검사
    if (!AuthCheck.hasPermission(user_id, 2)) {
        response.sendError(403);
        return;
    }

    // 발주번호 검사
    long po_id = 0;

    try {
        po_id = Long.parseLong(
                request.getParameter("po_id"));

        if (po_id <= 0) {
            throw new NumberFormatException();
        }

    } catch (NumberFormatException e) {
        response.sendError(400);
        return;
    }

    // 배송 정보 가져오기
    String carrier_id =
            request.getParameter("carrier_id");

    String tracking_number =
            request.getParameter("tracking_number");
	
    //bean
    ShipmentBean bean = new ShipmentBean();

    bean.setPo_id(po_id);
    bean.setCarrier_id(carrier_id);
    bean.setTracking_number(tracking_number);
    bean.setRegistered_by(user_id);

    //배송 등록 처리
    try {

        ShipmentDAO.getInstance()
                .registerShipment(bean, user_id);

        response.sendRedirect("shipmentList.jsp");
        return;

    } catch (SQLException e) {

        application.log("배송 등록 실패", e);
%>
<script>
    alert("배송 등록에 실패했습니다. 발주 상태 및 배송 정보를 확인하세요.");
    location.href = "shipmentForm.jsp";
</script>
<%
    }
%>
