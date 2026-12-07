<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList" %>
<%@ page import="masterdata.bean.ProductBean" %>
<%@ page import="masterdata.bean.SupplierBean" %>
<%@ page import="masterdata.dao.ProductDAO" %>
<%@ page import="masterdata.dao.SupplierDAO" %>
<%@ page import="common.AuthCheck" %>
<%@ page import="common.HtmlUtil" %>
<%@ page import="user.bean.SupplyManagerBean" %>
<%@ page import="user.dao.SupplyManagerDAO" %>
<%@ include file="/common/top.jsp" %>
<%
    request.setCharacterEncoding("UTF-8");

    String msg = null;
    String url = "productList.jsp";
    String userId = (String) session.getAttribute("user_id");
    int permission = 0;

    // 세션 아이디로 현재 계정의 권한을 확인
    if (userId == null || userId.isBlank()) {
        msg = "로그인이 필요합니다.";
        url = "../user/login.jsp";
    } else if (AuthCheck.hasPermission(userId, 1)) {
        permission = 1;
    } else if (AuthCheck.hasPermission(userId, 2)) {
        permission = 2;
    } else if (AuthCheck.hasPermission(userId, 3)) {
        permission = 3;
    } else {
        msg = "상품을 조회할 권한이 없습니다.";
        url = "../common/dashboard.jsp";
    }

    // 공급업체 계정의 소속은 DB에서 조회
    Long supplyId = null;
    if (permission == 2) {
        SupplyManagerBean manager = SupplyManagerDAO.getInstance().getSupplyManager(userId);
        if (manager == null) {
            msg = "소속 공급업체 정보를 찾을 수 없습니다.";
            url = "../common/dashboard.jsp";
        } else {
            supplyId = manager.getSupply_id();
        }
    }

    if (msg == null) {
        String keyword = request.getParameter("keyword");
        String status = request.getParameter("status");
        if (keyword == null) keyword = "";
        if (status == null) status = "";

        // 창고 관리자는 발주 가능한 상품만 조회
        boolean onlyOrderable = permission == 3;
        if (onlyOrderable) {
            status = "Y";
        }

        SupplierDAO sDao = SupplierDAO.getInstance();
        ArrayList<ProductBean> list = ProductDAO.getInstance().getProductList(keyword, status, supplyId, onlyOrderable);
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>신발 상품 목록</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/common.css">
</head>
<body>
    <h2><%= (permission == 3) ? "발주 가능 상품 조회" : "신발 상품 관리" %></h2>

    <form method="get" action="productList.jsp" class="toolbar">
        <input type="text" name="keyword" value="<%= HtmlUtil.escape(keyword) %>" placeholder="상품명 / 브랜드 / 모델코드 / SKU 검색" style="width: 260px;">
        <% if (permission != 3) { %>
            <select name="status">
                <option value="" <%= "".equals(status) ? "selected" : "" %>>전체 상태</option>
                <option value="Y" <%= "Y".equals(status) ? "selected" : "" %>>사용 중 (Y)</option>
                <option value="N" <%= "N".equals(status) ? "selected" : "" %>>비활성 (N)</option>
            </select>
        <% } %>
        <button type="submit" class="btn line">검색</button>
        <a href="productList.jsp" class="btn line">초기화</a>

        <% if (permission == 1 || permission == 2) { %>
            <a href="productForm.jsp" class="btn" style="margin-left: auto;">+ 상품 등록</a>
        <% } %>
    </form>

    <table border="1">
        <thead>
            <tr>
                <th>상품번호</th>
                <th>SKU 코드</th>
                <th>공급업체</th>
                <th>브랜드</th>
                <th>모델코드</th>
                <th>상품명</th>
                <th>사이즈 / 색상</th>
                <th>공급단가</th>
                <th>상태</th>
            </tr>
        </thead>
        <tbody>
        <% if (list == null || list.isEmpty()) { %>
            <tr>
                <td colspan="9" style="text-align: center; padding: 24px;">조회된 신발 상품이 없습니다.</td>
            </tr>
        <% } else {
            for (ProductBean p : list) {
                SupplierBean sb = sDao.getSupplier(p.getSupply_id());
                String supplyName = (sb != null) ? sb.getSupply_name() : ("업체#" + p.getSupply_id());
        %>
            <tr>
                <td><%= p.getProduct_id() %></td>
                <td><strong><%= HtmlUtil.escape(p.getSku_code()) %></strong></td>
                <td><%= HtmlUtil.escape(supplyName) %></td>
                <td><%= HtmlUtil.escape(p.getBrand()) %></td>
                <td><%= HtmlUtil.escape(p.getModel_code()) %></td>
                <td>
                    <a href="productDetail.jsp?product_id=<%= p.getProduct_id() %>">
                        <%= HtmlUtil.escape(p.getProduct_name()) %>
                    </a>
                </td>
                <td><%= p.getShoe_size() %>mm / <%= HtmlUtil.escape(p.getColor()) %></td>
                <td><%= (p.getSupply_price() != null) ? String.format("%,d원", p.getSupply_price()) : "미정" %></td>
                <td>
                    <% if ("Y".equals(p.getStatus())) { %>
                        <span class="badge ok">사용중</span>
                    <% } else { %>
                        <span class="badge no">비활성</span>
                    <% } %>
                </td>
            </tr>
        <%  }
           } %>
        </tbody>
    </table>
</body>
</html>
<% } else { %>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<% } %>
<%@ include file="/common/bottom.jsp" %>