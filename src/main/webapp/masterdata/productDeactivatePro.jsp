<%@page import="common.AuthCheck"%>
<%@page import="masterdata.dao.ProductDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    String msg = null;
    String url = "productList.jsp";
    String loginUserId = (String) session.getAttribute("user_id");

    // 로그인과 권한을 확인하고 POST 요청만 처리
    if (loginUserId == null || loginUserId.isBlank()) {
        msg = "로그인이 필요합니다.";
        url = "../user/login.jsp";
    } else if (!AuthCheck.hasPermission(loginUserId, 1) && !AuthCheck.hasPermission(loginUserId, 2)) {
        msg = "상품을 비활성화할 권한이 없습니다.";
        url = "../common/dashboard.jsp";
    } else if (!"POST".equals(request.getMethod())) {
        msg = "상품 화면에서 다시 시도해 주세요.";
    }

    long productId = 0;
    if (msg == null) {
        try {
            productId = Long.parseLong(request.getParameter("product_id"));
        } catch (NumberFormatException e) {
            productId = 0;
        }

        if (productId <= 0 || productId > 9_999_999_999L) {
            msg = "상품 번호를 확인해 주세요.";
        }
    }

    // DAO에서도 공급업체 소속을 다시 확인
    if (msg == null) {
        int cnt = ProductDAO.getInstance().deactivateProduct(productId, loginUserId);
        if (cnt == 1) {
            msg = "상품 비활성화 성공";
        } else if (cnt == 0) {
            msg = "이미 비활성화되었거나 존재하지 않는 상품입니다.";
        } else if (cnt == -2) {
            msg = "해당 상품을 비활성화할 권한이 없습니다.";
        } else {
            msg = "상품 비활성화 실패";
        }
    }
%>

<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
