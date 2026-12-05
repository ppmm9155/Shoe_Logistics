<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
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

    long productId = 0;
    try {
        productId = Long.parseLong(request.getParameter("product_id"));
    } catch (Exception e) {
        out.println("<script>alert('잘못된 상품 번호입니다.'); location.href='productList.jsp';</script>");
        return;
    }

    ProductDAO pDao = ProductDAO.getInstance();
    ProductBean p = pDao.getProduct(productId);
    if (p == null) {
        out.println("<script>alert('존재하지 않는 상품입니다.'); location.href='productList.jsp';</script>");
        return;
    }

    if (permission == 2 && (sessionSupplyId == null || p.getSupply_id() != sessionSupplyId.longValue())) {
        out.println("<script>alert('소속 공급업체의 상품만 조회할 수 있습니다.'); location.href='productList.jsp';</script>");
        return;
    }
    if (permission == 3 && !"Y".equals(p.getStatus())) {
        out.println("<script>alert('비활성 상품은 조회할 수 없습니다.'); location.href='productList.jsp';</script>");
        return;
    }

    SupplierBean sb = SupplierDAO.getInstance().getSupplier(p.getSupply_id());
    String supplyName = (sb != null) ? sb.getSupply_name() : ("업체#" + p.getSupply_id());

    boolean hasHistory = pDao.hasTradeHistory(productId);
    boolean canManage = (permission == 1) || (permission == 2 && sessionSupplyId != null && p.getSupply_id() == sessionSupplyId.longValue());
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>신발 상품 상세정보</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/common.css">
</head>
<body>
    <h2>신발 상품 상세정보</h2>

    <div class="form-box">
        <table border="1">
            <tbody>
                <tr>
                    <th style="width: 180px;">상품번호</th>
                    <td><%= p.getProduct_id() %></td>
                    <th style="width: 180px;">상태</th>
                    <td>
                        <% if ("Y".equals(p.getStatus())) { %>
                            <span class="badge ok">사용중 (Y)</span>
                        <% } else { %>
                            <span class="badge no">비활성 (N)</span>
                        <% } %>
                    </td>
                </tr>
                <tr>
                    <th>SKU 코드</th>
                    <td><strong><%= p.getSku_code() %></strong></td>
                    <th>공급업체</th>
                    <td><%= supplyName %> (ID: <%= p.getSupply_id() %>)</td>
                </tr>
                <tr>
                    <th>브랜드</th>
                    <td><%= p.getBrand() %></td>
                    <th>모델코드</th>
                    <td><%= p.getModel_code() %></td>
                </tr>
                <tr>
                    <th>상품명</th>
                    <td colspan="3"><%= p.getProduct_name() %></td>
                </tr>
                <tr>
                    <th>사이즈</th>
                    <td><%= p.getShoe_size() %> mm</td>
                    <th>색상</th>
                    <td><%= p.getColor() %></td>
                </tr>
                <tr>
                    <th>현재 공급단가</th>
                    <td colspan="3"><%= (p.getSupply_price() != null) ? String.format("%,d 원", p.getSupply_price()) : "미정 (NULL)" %></td>
                </tr>
                <tr>
                    <th>상품 설명</th>
                    <td colspan="3" style="white-space: pre-wrap;"><%= (p.getDescription() != null) ? p.getDescription() : "-" %></td>
                </tr>
                <tr>
                    <th>거래 이력 여부</th>
                    <td colspan="3">
                        <%= hasHistory ? "있음 (발주/입출고 이력이 존재하여 업체·SKU·브랜드·모델·사이즈·색상 변경 불가)" : "없음 (전체 항목 수정 가능)" %>
                    </td>
                </tr>
            </tbody>
        </table>

        <div style="display: flex; gap: 8px; justify-content: flex-end; margin-top: 16px;">
            <a href="productList.jsp" class="btn line">목록으로</a>

            <% if (canManage) { %>
                <a href="productForm.jsp?product_id=<%= p.getProduct_id() %>" class="btn">수정</a>

                <% if ("Y".equals(p.getStatus())) { %>
                    <form method="post" action="productDeactivatePro.jsp" style="display: inline;"
                          onsubmit="return confirm('이 상품을 비활성화(사용 중지)하시겠습니까?\n기존 발주·재고 이력은 유지되며 신규 발주만 제한됩니다.');">
                        <input type="hidden" name="product_id" value="<%= p.getProduct_id() %>">
                        <button type="submit" class="btn line">비활성화</button>
                    </form>
                <% } %>
            <% } %>
        </div>
    </div>
</body>
</html>