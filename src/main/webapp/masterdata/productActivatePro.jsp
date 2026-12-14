<%@page import="common.AuthCheck"%>
<%@page import="masterdata.dao.ProductDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

    String user_id = (String) session.getAttribute("user_id");
    String msg = null;
    String url = "productList.jsp";
    long product_id = 0;

    // 로그인 및 관리자 권한 검사
    if(user_id == null || user_id.isBlank()){
        msg = "로그인이 필요합니다";
        url = "../user/login.jsp";
    }else if(!AuthCheck.hasPermission(user_id, 1)){
        msg = "관리자만 상품을 재활성화할 수 있습니다";
        url = "../common/dashboard.jsp";
    }else if(!"POST".equals(request.getMethod())){
        msg = "상품 화면에서 다시 시도해 주세요";
    }

    // 상품 번호 유효성 검사
    if(msg == null){
        try {
            product_id = Long.parseLong(request.getParameter("product_id"));

            if(product_id <= 0 || product_id > 9999999999L){
                msg = "올바르지 않은 상품 번호입니다";
            }
        }catch(NumberFormatException e) {
            msg = "올바르지 않은 상품 번호입니다";
        }
    }

    // 상품 재활성화
    if(msg == null){
        ProductDAO pdao = ProductDAO.getInstance();
        int cnt = pdao.activateProduct(product_id, user_id);

        if(cnt == 1){
            msg = "상품 재활성화 성공";
            url = "productDetail.jsp?product_id=" + product_id;
        }else if(cnt == 0){
            msg = "상품이 존재하지 않거나 이미 활성화되었거나 공급업체 계약이 종료되었습니다";
        }else if(cnt == -2){
            msg = "상품을 재활성화할 권한이 없습니다";
            url = "../common/dashboard.jsp";
        }else{
            msg = "상품 재활성화 실패";
        }
    }
%>

<script type="text/javascript">
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>
