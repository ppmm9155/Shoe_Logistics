<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="purchase.bean.PurchaseOrderBean" %>
<%@ page import="purchase.dao.PurchaseOrderDAO" %>

<%
    request.setCharacterEncoding("UTF-8");

    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendRedirect("orderList.jsp");
        return;
    }

    String userId = (String) session.getAttribute("user_id");
    Integer permission = (Integer) session.getAttribute("permission");

    if (userId == null || permission == null || permission != 3) {
        out.println("<script>alert('창고 관리자 권한이 필요합니다.'); location.href='../user/login.jsp';</script>");
        return;
    }

    String poIdStr = request.getParameter("po_id");
    String qtyStr = request.getParameter("order_quantity");

    long orderQuantity = 0;
    try {
        orderQuantity = Long.parseLong(qtyStr != null ? qtyStr.trim() : "");
    } catch (Exception e) {
        orderQuantity = 0;
    }

    if (orderQuantity <= 0) {
        out.println("<script>alert('발주 수량은 1 이상이어야 합니다.'); history.back();</script>");
        return;
    }

    PurchaseOrderDAO dao = PurchaseOrderDAO.getInstance();
    int result = 0;

    if (poIdStr == null || poIdStr.trim().isEmpty()) {
        long productId = 0;
        try {
            productId = Long.parseLong(request.getParameter("product_id").trim());
        } catch (Exception e) {
            out.println("<script>alert('상품을 올바르게 선택하세요.'); history.back();</script>");
            return;
        }

        PurchaseOrderBean bean = new PurchaseOrderBean();
        bean.setProduct_id(productId);
        bean.setOrder_quantity(orderQuantity);

        result = dao.insertOrder(bean, userId);

        if (result == 1) {
            out.println("<script>alert('발주 요청이 등록되었습니다.'); location.href='orderList.jsp';</script>");
        } else if (result == -2) {
            out.println("<script>alert('창고 관리자 권한 또는 담당 창고가 유효하지 않습니다.'); history.back();</script>");
        } else if (result == -3) {
            out.println("<script>alert('존재하지 않거나 비활성화된 상품입니다.'); history.back();</script>");
        } else if (result == -4) {
            out.println("<script>alert('공급업체의 계약 기간이 유효하지 않아 발주할 수 없습니다.'); history.back();</script>");
        } else {
            out.println("<script>alert('발주 등록에 실패했습니다.'); history.back();</script>");
        }
    } else {
        long poId = 0;
        try {
            poId = Long.parseLong(poIdStr.trim());
        } catch (Exception e) {
            out.println("<script>alert('잘못된 발주 번호입니다.'); history.back();</script>");
            return;
        }

        result = dao.updateOrderQuantity(poId, orderQuantity, userId);

        if (result == 1) {
            out.println("<script>alert('발주 수량이 수정되었습니다.'); location.href='orderDetail.jsp?po_id=" + poId + "';</script>");
        } else if (result == -2) {
            out.println("<script>alert('담당 창고의 발주만 수정할 수 있습니다.'); history.back();</script>");
        } else if (result == 0) {
            out.println("<script>alert('승인 전(REQUESTED) 상태의 발주만 수정할 수 있습니다.'); history.back();</script>");
        } else {
            out.println("<script>alert('발주 수량 수정에 실패했습니다.'); history.back();</script>");
        }
    }
%>