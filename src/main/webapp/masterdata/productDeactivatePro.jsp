<%@page import="common.AuthCheck"%>
<%@page import="masterdata.dao.ProductDAO"%>

<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

    // 로그인 확인
    String loginUserId = (String)session.getAttribute("user_id");

    if(loginUserId == null || loginUserId.trim().equals("")) {
        response.sendRedirect(request.getContextPath() + "/user/login.jsp");
        return;
    }

    // 관리자 또는 공급업체 권한 확인
    if(!AuthCheck.hasPermission(loginUserId, 1)
        && !AuthCheck.hasPermission(loginUserId, 2)) {

        response.sendError(403);
        return;
    }

    // POST 요청 확인
    if(!request.getMethod().equalsIgnoreCase("POST")) {
        response.sendError(405);
        return;
    }

    // 상품 번호 전달받기
    String product_id = request.getParameter("product_id");

    int cnt = -1;

    String msg = "";
    String url = "productList.jsp";

    if(product_id == null || product_id.trim().equals("")) {
        msg = "상품 번호가 전달되지 않았습니다.";
    }
    else {
        long productId = 0;

        try {
            productId = Long.parseLong(product_id);
        }
        catch(NumberFormatException e) {
            productId = 0;
        }
        if(productId <= 0) {
            msg = "올바르지 않은 상품 번호입니다.";
        }
        else {
            // 상품 DAO 객체 생성
            ProductDAO pdao = ProductDAO.getInstance();

            // 상품 비활성화 처리
            cnt = pdao.deactivateProduct(productId, loginUserId);

            if(cnt == 1) {
                msg = "상품 비활성화 성공";
            }
            else if(cnt == 0) {
                msg = "이미 비활성화되었거나 존재하지 않는 상품입니다.";
            }
            else if(cnt == -2) {
                msg = "해당 상품을 비활성화할 권한이 없습니다.";
            }
            else {
                msg = "상품 비활성화 실패";
            }
        }
    }
%>

<script type="text/javascript">
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>