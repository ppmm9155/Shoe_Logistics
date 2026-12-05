<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList" %>
<%@ page import="masterdata.bean.ProductBean" %>
<%@ page import="masterdata.bean.SupplierBean" %>
<%@ page import="masterdata.dao.ProductDAO" %>
<%@ page import="masterdata.dao.SupplierDAO" %>
<%
    request.setCharacterEncoding("UTF-8");

    String userId = (String) session.getAttribute("user_id");
    Integer permissionObj = (Integer) session.getAttribute("permission");
    if (userId == null || permissionObj == null) {
        response.sendRedirect(request.getContextPath() + "/user/login.jsp");
        return;
    }
    int permission = permissionObj.intValue();
    Object supplyAttr = session.getAttribute("supply_id");
    Long sessionSupplyId = (supplyAttr instanceof Number) ? ((Number) supplyAttr).longValue() : null;

    if (permission == 2 && sessionSupplyId == null) {
        out.println("<script>alert('소속 공급업체 정보가 유효하지 않습니다.'); history.back();</script>");
        return;
    }

    String keyword = request.getParameter("keyword");
    String status = request.getParameter("status");
    if (keyword == null) keyword = "";
    if (status == null) status = "";

    Long supplyFilter = (permission == 2) ? sessionSupplyId : null;
    boolean onlyOrderable = (permission == 3);
    if (permission == 3) {
        status = "Y";
    }

    ProductDAO pDao = ProductDAO.getInstance();
    SupplierDAO sDao = SupplierDAO.getInstance();
    ArrayList<ProductBean> list = pDao.getProductList(keyword, status, supplyFilter, onlyOrderable);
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
        <input type="text" name="keyword" value="<%= keyword %>" placeholder="상품명 / 브랜드 / 모델코드 / SKU 검색" style="width: 260px;">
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
                <td><strong><%= p.getSku_code() %></strong></td>
                <td><%= supplyName %></td>
                <td><%= p.getBrand() %></td>
                <td><%= p.getModel_code() %></td>
                <td>
                    <a href="productDetail.jsp?product_id=<%= p.getProduct_id() %>">
                        <%= p.getProduct_name() %>
                    </a>
                </td>
                <td><%= p.getShoe_size() %>mm / <%= p.getColor() %></td>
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