<%@ page import="common.SupplierUtil" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="masterdata.bean.ProductBean" %>
<%@ page import="masterdata.bean.SupplierBean" %>
<%@ page import="masterdata.dao.ProductDAO" %>
<%@ page import="masterdata.dao.SupplierDAO" %>
<%@ page import="common.AuthCheck" %>
<%@ page import="common.HtmlUtil" %>
<%@ page import="user.bean.SupplyManagerBean" %>
<%@ page import="user.dao.SupplyManagerDAO" %>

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

    ProductDAO pDao = ProductDAO.getInstance();
    ProductBean p = null;
    SupplierBean supplier = null;

    if (msg == null) {
        p = pDao.getProduct(productId, permission == 3);
        if (p == null || (permission == 2 && p.getSupply_id() != supplyId)) {
            msg = permission == 3 ? "발주 가능한 상품만 조회할 수 있습니다."
                    : "상품을 찾을 수 없거나 조회 권한이 없습니다.";
        } else {
            supplier = SupplierDAO.getInstance().getSupplier(p.getSupply_id());
        }
    }

    if (msg == null) {
        String supplyName = supplier != null ? supplier.getSupply_name() : "공급업체";
        boolean hasHistory = pDao.hasTradeHistory(productId);
        boolean canManage = permission == 1 || permission == 2;
%>
<%@ include file="/common/top.jsp" %>
<div class="detail-container"> 
    <h2>신발 상품 상세정보</h2>

    <div class="detail-section">
        <table class="detail-table" border="1">
            <tbody>
                <tr>
                    <th>상품번호</th>
                    <td><%= p.getProduct_id() %></td>
                    <th>상태</th>
                    <td>
                        <% if ("Y".equals(p.getStatus())) { %>
                            <span class="badge ok">사용 중</span>
                        <% } else { %>
                            <span class="badge no">비활성</span>
                        <% } %>
                    </td>
                </tr>
                <tr>
                    <th>SKU 코드</th>
                    <td><strong><%= HtmlUtil.escape(p.getSku_code()) %></strong></td>
                    <th>공급업체</th>
                    <td><span class="<%=permission != 2 ? "supplier-label " + SupplierUtil.colorClass(p.getSupply_id()) : ""%>"><%=HtmlUtil.escape(SupplierUtil.label(supplyName, p.getSupply_id()))%></span></td>
                </tr>
                <tr>
                    <th>브랜드</th>
                    <td><%= HtmlUtil.escape(p.getBrand()) %></td>
                    <th>모델코드</th>
                    <td><%= HtmlUtil.escape(p.getModel_code()) %></td>
                </tr>
                <tr>
                    <th>상품명</th>
                    <td colspan="3"><%= HtmlUtil.escape(p.getProduct_name()) %></td>
                </tr>
                <tr>
                    <th>사이즈</th>
                    <td><%= p.getShoe_size() %> mm</td>
                    <th>색상</th>
                    <td><%= HtmlUtil.escape(p.getColor()) %></td>
                </tr>
                <tr>
                    <th>현재 공급단가</th>
                    <td colspan="3"><%= (p.getSupply_price() != null) ? String.format("%,d 원", p.getSupply_price()) : "미정 (NULL)" %></td>
                </tr>
                <tr>
                    <th>상품 설명</th>
                    <td colspan="3" style="white-space: pre-wrap;"><%= (p.getDescription() != null) ? HtmlUtil.escape(p.getDescription()) : "-" %></td>
                </tr>
                <tr>
                    <th>거래 이력 여부</th>
                    <td colspan="3">
                        <%= hasHistory ? "있음 (발주/입출고 이력이 존재하여 업체·SKU·브랜드·모델·사이즈·색상 변경 불가)" : "없음" %>
                    </td>
                </tr>
            </tbody>
        </table>

        <div class="detail-footer">
            <a href="productList.jsp" class="btn line">목록으로</a>

            <% if (canManage && "Y".equals(p.getStatus())) { %>
                <a href="productForm.jsp?product_id=<%= p.getProduct_id() %>" class="btn">수정</a>

                <% if ("Y".equals(p.getStatus())) { %>
                    <form method="post" action="productDeactivatePro.jsp" style="display: inline;"
                          onsubmit="return confirm('이 상품을 비활성화(사용 중지)하시겠습니까?\n기존 발주·재고 이력은 유지되며 신규 발주만 제한됩니다.');">
                        <input type="hidden" name="product_id" value="<%= p.getProduct_id() %>">
                        <button type="submit" class="btn danger">비활성화</button>
                    </form>
                <% } %>
            <% }else if(permission == 1 && "N".equals(p.getStatus())){ %>
                <form method="post" action="productActivatePro.jsp" style="display: inline;"
                      onsubmit="return confirm('이 상품을 다시 활성화하시겠습니까?');">
                    <input type="hidden" name="product_id" value="<%=p.getProduct_id()%>">
                    <button type="submit" class="btn">재활성화</button>
                </form>
            <% } %>
        </div>
    </div>
    </div>
<%@ include file="/common/bottom.jsp" %>
<% } else { %>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<% } %>
