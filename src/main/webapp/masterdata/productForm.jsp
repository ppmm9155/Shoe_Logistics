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

    if (permission != 1 && permission != 2) {
        out.println("<script>alert('상품 등록 및 수정 권한이 없습니다.'); location.href='productList.jsp';</script>");
        return;
    }
    if (permission == 2 && sessionSupplyId == null) {
        out.println("<script>alert('소속 공급업체 정보가 없습니다.'); location.href='productList.jsp';</script>");
        return;
    }

    String idParam = request.getParameter("product_id");
    boolean isEdit = (idParam != null && !idParam.trim().isEmpty());
    ProductBean product = new ProductBean();
    boolean hasHistory = false;
    String currentSupplyName = "";

    ProductDAO pDao = ProductDAO.getInstance();
    SupplierDAO sDao = SupplierDAO.getInstance();

    if (isEdit) {
        long productId = Long.parseLong(idParam.trim());
        product = pDao.getProduct(productId);
        if (product == null) {
            out.println("<script>alert('존재하지 않는 상품입니다.'); location.href='productList.jsp';</script>");
            return;
        }
        if (permission == 2 && product.getSupply_id() != sessionSupplyId.longValue()) {
            out.println("<script>alert('소속 공급업체의 상품만 수정할 수 있습니다.'); location.href='productList.jsp';</script>");
            return;
        }
        hasHistory = pDao.hasTradeHistory(productId);
        SupplierBean sb = sDao.getSupplier(product.getSupply_id());
        currentSupplyName = (sb != null) ? sb.getSupply_name() : ("업체#" + product.getSupply_id());
    } else if (permission == 2) {
        SupplierBean sb = sDao.getSupplier(sessionSupplyId.longValue());
        currentSupplyName = (sb != null) ? sb.getSupply_name() : ("업체#" + sessionSupplyId);
    }

    ArrayList<SupplierBean> activeSuppliers = sDao.getActiveSupplierList();
    boolean lockIdentity = isEdit && hasHistory;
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
        <input type="hidden" name="mode" value="<%= isEdit ? "edit" : "create" %>">
        <% if (isEdit) { %>
            <input type="hidden" name="product_id" value="<%= product.getProduct_id() %>">
        <% } %>

        <div class="form-row">
            <label>공급업체 *</label>
            <% if (permission == 2) { %>
                <input type="hidden" name="supply_id" value="<%= sessionSupplyId %>">
                <input type="text" value="<%= currentSupplyName %> (ID: <%= sessionSupplyId %>)" readonly>
            <% } else if (lockIdentity) { %>
                <input type="hidden" name="supply_id" value="<%= product.getSupply_id() %>">
                <input type="text" value="<%= currentSupplyName %> (ID: <%= product.getSupply_id() %>)" readonly>
            <% } else { %>
                <select name="supply_id" required>
                    <option value="">-- 활성 공급업체 선택 --</option>
                    <% for (SupplierBean s : activeSuppliers) {
                        boolean selected = isEdit && (s.getSupply_id() == product.getSupply_id()); %>
                        <option value="<%= s.getSupply_id() %>" <%= selected ? "selected" : "" %>>
                            <%= s.getSupply_name() %> (ID: <%= s.getSupply_id() %>)
                        </option>
                    <% } %>
                </select>
            <% } %>
        </div>

        <div class="form-row">
            <label>상품명 *</label>
            <input type="text" name="product_name" maxlength="100" required
                   value="<%= isEdit ? product.getProduct_name() : "" %>" placeholder="예: 에어 포스 1 로우">
        </div>

        <div class="form-row">
            <label>브랜드 *</label>
            <input type="text" name="brand" maxlength="60" required
                   value="<%= isEdit ? product.getBrand() : "" %>" <%= lockIdentity ? "readonly" : "" %> placeholder="예: NIKE">
        </div>

        <div class="form-row">
            <label>모델코드 *</label>
            <input type="text" name="model_code" maxlength="50" required
                   value="<%= isEdit ? product.getModel_code() : "" %>" <%= lockIdentity ? "readonly" : "" %> placeholder="예: CW2288-111">
        </div>

        <div class="form-row">
            <label>신발 사이즈 (mm) *</label>
            <input type="number" step="0.5" min="1" name="shoe_size" required
                   value="<%= isEdit ? product.getShoe_size() : "" %>" <%= lockIdentity ? "readonly" : "" %> placeholder="예: 260">
        </div>

        <div class="form-row">
            <label>색상 *</label>
            <input type="text" name="color" maxlength="50" required
                   value="<%= isEdit ? product.getColor() : "" %>" <%= lockIdentity ? "readonly" : "" %> placeholder="예: 화이트">
        </div>

        <div class="form-row">
            <label>SKU 코드 (고유값) *</label>
            <input type="text" name="sku_code" maxlength="60" required
                   value="<%= isEdit ? product.getSku_code() : "" %>" <%= lockIdentity ? "readonly" : "" %> placeholder="예: NK-CW2288-260-WHT">
        </div>

        <div class="form-row">
            <label>현재 공급단가 (원)</label>
            <input type="number" min="0" name="supply_price"
                   value="<%= (isEdit && product.getSupply_price() != null) ? product.getSupply_price() : "" %>" placeholder="미정 시 비워두세요">
        </div>

        <div class="form-row">
            <label>상품 설명</label>
            <textarea name="description" rows="4" maxlength="500" placeholder="신발 소재, 특징 등 추가 설명"><%= (isEdit && product.getDescription() != null) ? product.getDescription() : "" %></textarea>
        </div>

        <div style="display: flex; gap: 8px; justify-content: flex-end; margin-top: 16px;">
            <a href="<%= isEdit ? "productDetail.jsp?product_id=" + product.getProduct_id() : "productList.jsp" %>" class="btn line">취소</a>
            <button type="submit" class="btn"><%= isEdit ? "수정 저장" : "상품 등록" %></button>
        </div>
    </form>
</body>
</html>