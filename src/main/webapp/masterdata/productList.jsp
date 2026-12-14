<%@ page import="common.SupplierUtil" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList" %>
<%@ page import="masterdata.bean.ProductBean" %>
<%@ page import="masterdata.bean.SupplierBean" %>
<%@ page import="masterdata.dao.ProductDAO" %>
<%@ page import="masterdata.dao.SupplierDAO" %>
<%@ page import="common.AuthCheck" %>
<%@ page import="common.Paging" %>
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

    if (msg == null) {
    	String keyword = request.getParameter("keyword");
    	String status = request.getParameter("status");
    	String shoeSizeParam = request.getParameter("shoeSize");
    	String color = request.getParameter("color");

    	if (keyword == null) keyword = "";
    	if (status == null) status = "";
    	if (shoeSizeParam == null) shoeSizeParam = "";
    	if (color == null) color = "";

    	Double shoeSize = null;
    	String searchError = null;

    	// 사이즈 숫자 확인
    	if (!shoeSizeParam.trim().equals("")) {
    	    try {
    	        shoeSize = Double.valueOf(shoeSizeParam.trim());
    	        if (Double.isNaN(shoeSize) || Double.isInfinite(shoeSize)
    	                || shoeSize <= 0 || shoeSize > 9999.9) {
    	            searchError = "올바른 사이즈를 입력해 주세요.";
    	            shoeSize = null;
    	        }
    	    } catch (NumberFormatException e) {
    	        searchError = "사이즈는 숫자로 입력해 주세요.";
    	    }
    	}
        // 창고 관리자는 발주 가능한 상품만 조회
        boolean onlyOrderable = permission == 3;
        if (onlyOrderable) {
            status = "Y";
        }
        
        SupplierDAO sDao = SupplierDAO.getInstance();
        ArrayList<ProductBean> list = new ArrayList<ProductBean>();

        int productCount = 0;
        if (searchError == null) {
            ProductDAO pDao = ProductDAO.getInstance();
            productCount = pDao.getProductCount(keyword, status, shoeSize, color, supplyId, onlyOrderable);
            Paging productPaging = new Paging(request.getParameter("pageNum"), productCount);
            if(productCount >= 0){
                list = pDao.getProductList(keyword, status, shoeSize, color, supplyId, onlyOrderable,
                    productPaging.getStartRow(), productPaging.getEndRow());
            }
            if(productCount < 0 || list == null){
                searchError = "상품 목록 조회 중 오류가 발생했습니다.";
            }else{
                request.setAttribute("paging", productPaging);
            }
        }
%>
<%@ include file="/common/top.jsp" %>
    <h2><%= (permission == 3) ? "발주 가능 상품 조회" : "신발 상품 관리" %></h2>
    <% if (searchError != null) { %>
    <script>
        alert("<%=searchError%>");
    </script>
	<% } %>

<form method="get" action="productList.jsp" class="toolbar">

    <input type="text"
        name="keyword"
        value="<%= HtmlUtil.escape(keyword) %>"
        placeholder="상품명 / 브랜드 / 모델코드 / SKU 검색"
        style="width: 260px;">

    <input type="number"
        name="shoeSize"
        value="<%= HtmlUtil.escape(shoeSizeParam) %>"
        placeholder="사이즈(mm)"
        min="0.1"
        max="9999.9"
        step="0.1"
        style="width: 110px;">

    <input type="text"
        name="color"
        value="<%= HtmlUtil.escape(color) %>"
        placeholder="색상 검색"
        maxlength="150"
        style="width: 120px;">
        
        <% if (permission != 3) { %>
            <select name="status">
                <option value="" <%= "".equals(status) ? "selected" : "" %>>전체 상태</option>
                <option value="Y" <%= "Y".equals(status) ? "selected" : "" %>>사용 중</option>
                <option value="N" <%= "N".equals(status) ? "selected" : "" %>>비활성</option>
            </select>
        <% } %>
        <button type="submit" class="btn">검색</button>
        <a href="productList.jsp" class="btn line">초기화</a>

        <% if (permission == 1 || permission == 2) { %>
            <a href="productForm.jsp" class="btn toolbar-register">+ 상품 등록</a>
        <% } %>
    </form>

    <p class="list-count">조회 결과 <strong><%=Math.max(0, productCount)%></strong>건</p>
    <div class="list-table-wrap">
<table class="list-table">
        <thead>
            <tr>
                <th>상품번호</th>
                <th>SKU 코드</th>
                <th>공급업체</th>
                <th>브랜드</th>
                <th>모델코드</th>
                <th>상품명</th>
                <th>사이즈 / 색상</th>
                <th class="num-cell">공급단가</th>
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
                String supplyName = (sb != null) ? sb.getSupply_name() : "공급업체";
        %>
            <tr>
                <td><%= p.getProduct_id() %></td>
                <td><strong><%= HtmlUtil.escape(p.getSku_code()) %></strong></td>
                <td><span class="<%=permission != 2 ? "supplier-label " + SupplierUtil.colorClass(p.getSupply_id()) : ""%>"><%=HtmlUtil.escape(SupplierUtil.label(supplyName, p.getSupply_id()))%></span></td>
                <td><%= HtmlUtil.escape(p.getBrand()) %></td>
                <td><%= HtmlUtil.escape(p.getModel_code()) %></td>
                <td>
                    <a href="productDetail.jsp?product_id=<%= p.getProduct_id() %>">
                        <%= HtmlUtil.escape(p.getProduct_name()) %>
                    </a>
                </td>
                <td><%= p.getShoe_size() %>mm / <%= HtmlUtil.escape(p.getColor()) %></td>
                <td class="num-cell"><%= (p.getSupply_price() != null) ? String.format("%,d원", p.getSupply_price()) : "미정" %></td>
                <td>
                    <% if ("Y".equals(p.getStatus())) { %>
                        <span class="badge ok">사용 중</span>
                    <% } else { %>
                        <span class="badge no">비활성</span>
                    <% } %>
                </td>
            </tr>
        <%  }
           } %>
        </tbody>
    </table>
</div>
<jsp:include page="/common/paging.jsp" />
<%@ include file="/common/bottom.jsp" %>
    
<% } else { %>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<% } %>
