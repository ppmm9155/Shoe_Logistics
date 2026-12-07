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
    } else {
        msg = "상품 등록 및 수정 권한이 없습니다.";
        url = "productList.jsp";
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

    String idParam = request.getParameter("product_id");
    boolean isEdit = idParam != null;
    long productId = 0;
    if (msg == null && isEdit) {
        try {
            productId = Long.parseLong(idParam.trim());
        } catch (NumberFormatException e) {
            productId = 0;
        }

        if (productId <= 0 || productId > 9_999_999_999L) {
            msg = "상품 번호를 확인해 주세요.";
        }
    }

    ProductDAO pDao = ProductDAO.getInstance();
    SupplierDAO sDao = SupplierDAO.getInstance();
    ProductBean product = new ProductBean();
    boolean lockIdentity = false;
    String currentSupplyName = "";
    ArrayList<SupplierBean> activeSuppliers = new ArrayList<>();

    if (msg == null && isEdit) {
        product = pDao.getProduct(productId);
        if (product == null || (permission == 2 && product.getSupply_id() != supplyId)) {
            msg = "상품을 찾을 수 없거나 수정 권한이 없습니다.";
        } else if (!"Y".equals(product.getStatus())) {
            msg = "비활성 상품은 수정할 수 없습니다.";
        } else {
            lockIdentity = pDao.hasTradeHistory(productId);
        }
    }

    if (msg == null) {
        if (isEdit || permission == 2) {
            long currentSupplyId = isEdit ? product.getSupply_id() : supplyId;
            SupplierBean supplier = sDao.getSupplier(currentSupplyId);
            if (supplier == null || !"ACTIVE".equals(supplier.getStatus())) {
                msg = "계약이 활성 상태인 공급업체만 상품을 저장할 수 있습니다.";
            } else {
                currentSupplyName = supplier.getSupply_name();
            }
        } else {
            activeSuppliers = sDao.getActiveSupplierList();
        }
    }

    if (msg == null) {
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title><%= isEdit ? "신발 상품 수정" : "신발 상품 등록" %></title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/common.css">
<script>
function validateProductForm() {
    const form = document.productForm;
    if (!form.product_name.value.trim()) {
        alert("상품명을 입력하세요.");
        form.product_name.focus();
        return false;
    }
    <% if (!lockIdentity) { %>
    if (!form.supply_id.value) {
        alert("공급업체를 선택하세요.");
        form.supply_id.focus();
        return false;
    }
    if (!form.brand.value.trim()) {
        alert("브랜드를 입력하세요.");
        form.brand.focus();
        return false;
    }
    if (!form.model_code.value.trim()) {
        alert("모델코드를 입력하세요.");
        form.model_code.focus();
        return false;
    }
    const size = parseFloat(form.shoe_size.value);
    if (isNaN(size) || size <= 0) {
        alert("신발 사이즈는 0보다 큰 숫자로 입력하세요. (예: 260 또는 265.5)");
        form.shoe_size.focus();
        return false;
    }
    if (!form.color.value.trim()) {
        alert("색상을 입력하세요.");
        form.color.focus();
        return false;
    }
    if (!form.sku_code.value.trim()) {
        alert("SKU 코드를 입력하세요.");
        form.sku_code.focus();
        return false;
    }
    <% } %>
    if (form.supply_price.value.trim() !== "") {
        const price = Number(form.supply_price.value);
        if (isNaN(price) || price < 0) {
            alert("공급단가는 0 이상의 숫자로 입력하세요.");
            form.supply_price.focus();
            return false;
        }
    }
    return true;
}
</script>
</head>
<body>
    <h2><%= isEdit ? "신발 상품 수정" : "신발 상품 등록" %></h2>

    <% if (lockIdentity) { %>
        <p style="color: #b45309; background: #fffbeb; border: 1px solid #fde68a; padding: 10px 14px; border-radius: 6px; margin-bottom: 16px;">
            ※ 이 상품은 이미 발주 또는 입출고 거래 이력이 존재하므로 <strong>상품명, 현재 공급단가, 상품 설명</strong>만 수정할 수 있습니다.
        </p>
    <% } %>

    <form name="productForm" method="post" action="productSavePro.jsp" onsubmit="return validateProductForm();" class="form-box">
        <%-- 저장 JSP와 같은 등록·수정 구분값을 보냄 --%>
        <input type="hidden" name="mode" value="<%= isEdit ? "update" : "insert" %>">
        <% if (isEdit) { %>
            <input type="hidden" name="product_id" value="<%= product.getProduct_id() %>">
        <% } %>

        <div class="form-row">
            <label>공급업체 *</label>
            <% if (permission == 2) { %>
                <input type="hidden" name="supply_id" value="<%= supplyId %>">
                <input type="text" value="<%= HtmlUtil.escape(currentSupplyName) %> (ID: <%= supplyId %>)" readonly>
            <% } else if (isEdit) { %>
                <input type="hidden" name="supply_id" value="<%= product.getSupply_id() %>">
                <input type="text" value="<%= HtmlUtil.escape(currentSupplyName) %> (ID: <%= product.getSupply_id() %>)" readonly>
            <% } else { %>
                <select name="supply_id" required>
                    <option value="">-- 활성 공급업체 선택 --</option>
                    <% for (SupplierBean s : activeSuppliers) {
                        %>
                        <option value="<%= s.getSupply_id() %>">
                            <%= HtmlUtil.escape(s.getSupply_name()) %> (ID: <%= s.getSupply_id() %>)
                        </option>
                    <% } %>
                </select>
            <% } %>
        </div>

        <div class="form-row">
            <label>상품명 *</label>
            <input type="text" name="product_name" maxlength="100" required
                   value="<%= isEdit ? HtmlUtil.escape(product.getProduct_name()) : "" %>" placeholder="예: 에어 포스 1 로우">
        </div>

        <div class="form-row">
            <label>브랜드 *</label>
            <input type="text" name="brand" maxlength="60" required
                   value="<%= isEdit ? HtmlUtil.escape(product.getBrand()) : "" %>" <%= lockIdentity ? "readonly" : "" %> placeholder="예: NIKE">
        </div>

        <div class="form-row">
            <label>모델코드 *</label>
            <input type="text" name="model_code" maxlength="50" required
                   value="<%= isEdit ? HtmlUtil.escape(product.getModel_code()) : "" %>" <%= lockIdentity ? "readonly" : "" %> placeholder="예: CW2288-111">
        </div>

        <div class="form-row">
            <label>신발 사이즈 (mm) *</label>
            <input type="number" step="0.1" min="0.1" max="9999.9" name="shoe_size" required
                   value="<%= isEdit ? product.getShoe_size() : "" %>" <%= lockIdentity ? "readonly" : "" %> placeholder="예: 260">
        </div>

        <div class="form-row">
            <label>색상 *</label>
            <input type="text" name="color" maxlength="50" required
                   value="<%= isEdit ? HtmlUtil.escape(product.getColor()) : "" %>" <%= lockIdentity ? "readonly" : "" %> placeholder="예: 화이트">
        </div>

        <div class="form-row">
            <label>SKU 코드 (고유값) *</label>
            <input type="text" name="sku_code" maxlength="60" required
                   value="<%= isEdit ? HtmlUtil.escape(product.getSku_code()) : "" %>" <%= lockIdentity ? "readonly" : "" %> placeholder="예: NK-CW2288-260-WHT">
        </div>

        <div class="form-row">
            <label>현재 공급단가 (원)</label>
            <input type="number" min="0" name="supply_price"
                   value="<%= (isEdit && product.getSupply_price() != null) ? product.getSupply_price() : "" %>" placeholder="미정 시 비워두세요">
        </div>

        <div class="form-row">
            <label>상품 설명</label>
            <textarea name="description" rows="4" maxlength="500" placeholder="신발 소재, 특징 등 추가 설명"><%= (isEdit && product.getDescription() != null) ? HtmlUtil.escape(product.getDescription()) : "" %></textarea>
        </div>

        <div style="display: flex; gap: 8px; justify-content: flex-end; margin-top: 16px;">
            <a href="<%= isEdit ? "productDetail.jsp?product_id=" + product.getProduct_id() : "productList.jsp" %>" class="btn line">취소</a>
            <button type="submit" class="btn"><%= isEdit ? "수정 저장" : "상품 등록" %></button>
        </div>
    </form>
</body>
</html>
<% } else { %>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<% } %>
<%@ include file="/common/bottom.jsp" %>