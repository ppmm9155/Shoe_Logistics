<%@ page import="common.StorageUtil" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList" %>
<%@ page import="common.AuthCheck" %>
<%@ page import="common.HtmlUtil" %>
<%@ page import="purchase.bean.PurchaseOrderBean" %>
<%@ page import="purchase.dao.PurchaseOrderDAO" %>
<%@ page import="masterdata.bean.ProductBean" %>
<%@ page import="masterdata.bean.StorageBean" %>
<%@ page import="masterdata.dao.ProductDAO" %>
<%@ page import="masterdata.dao.StorageDAO" %>
<%@ page import="user.bean.StorageManagerBean" %>
<%@ page import="user.dao.StorageManagerDAO" %>

<%
request.setCharacterEncoding("UTF-8");

String loginUserId = (String)session.getAttribute("user_id");

String msg = null;

String url = request.getContextPath() + "/purchase/orderList.jsp"; 

// 로그인 및 권한 확인
if(loginUserId == null || loginUserId.trim().equals("")) {
    msg = "로그인이 필요합니다.";
    url = request.getContextPath() + "/user/login.jsp";
} else if(!AuthCheck.hasPermission(loginUserId, 3)) {
    msg = "창고 관리자만 발주를 요청하거나 수량을 수정할 수 있습니다.";
}

// 등록 또는 수정 모드
String mode = request.getParameter("mode");

if(mode == null || mode.trim().equals("")) {
    mode = "insert";
}

if(msg == null && !mode.equals("insert") && !mode.equals("update")) {
    msg = "잘못된 요청입니다.";
}

// 수정할 발주 번호
long poId = 0;

if(msg == null && mode.equals("update")) {
    try {
        poId = Long.parseLong(request.getParameter("po_id"));
    } catch(Exception e) {
        poId = 0;
    }
    if(poId <= 0) {
        msg = "수정할 발주 번호를 확인해 주세요.";
    }
}
// 필요한 데이터
StorageManagerBean manager = null;

StorageBean storage = null;

PurchaseOrderBean order = null;

ProductBean selectedProduct = null;

ArrayList<ProductBean> productList =
    new ArrayList<ProductBean>();

// 담당 창고 확인
if(msg == null) {
    manager = StorageManagerDAO.getInstance()
        .getStorageManager(loginUserId);
    if(manager == null || manager.getStorage_id() <= 0) {
        msg = "담당 창고 정보가 등록되어 있지 않습니다.";
    } else {
        storage = StorageDAO.getInstance()
            .getStorage(manager.getStorage_id());
        if(storage == null || !"Y".equals(storage.getStatus())) {
            msg = "담당 창고가 존재하지 않거나 운영 중이 아닙니다.";
        }
    }
}

// 기존 발주 수량 수정 모드
if(msg == null && mode.equals("update")) {

    // 조회 범위 및 발주 상태는 DAO에서도 확인해야 한다.
    order = PurchaseOrderDAO.getInstance()
        .getOrderDetail(poId, loginUserId);

    if(order == null || order.getStorage_id() != manager.getStorage_id()) {
        msg = "발주 내역이 없거나 수정 권한이 없습니다.";
    } else if(!"REQUESTED".equals(order.getOrder_status())) {
        msg = "발주 요청 상태에서만 수량을 수정할 수 있습니다.";
    } else {
        selectedProduct = ProductDAO.getInstance()
            .getProduct(order.getProduct_id());
        if(selectedProduct == null) {
            msg = "발주 상품 정보를 찾을 수 없습니다.";
        }
    }
}

// 신규 발주 상품 목록
if(msg == null && mode.equals("insert")) {
    // 활성 상품 및 활성 공급업체에 연결된 상품만 조회
    productList = ProductDAO.getInstance()
        .getProductList("", "Y", null, true);
    if(productList == null) {
        productList = new ArrayList<ProductBean>();
    }
}
if(msg == null) {
%>
<%@ include file="/common/top.jsp" %>
<script src="<%=request.getContextPath()%>/assets/js/validation.js"></script>

<script>
function checkOrderForm() {

    var form = document.orderForm;

    <% if(mode.equals("insert")) { %>
        if (!optionCheck(form.product_id, "상품")) return false;
    <% } %>

    if (!checkRequired(form.order_quantity, "발주 수량")) return false;

    if (!checkNumber(form.order_quantity, "발주 수량")) return false;

    if (!biggerThanZero(form.order_quantity, "발주 수량")) return false;

    return true;
}
</script>

<h2>
    <%=mode.equals("insert") ? "신규 발주 요청" : "발주 수량 수정"%>
</h2>

<div class="form-box order-form-box" style="width:900px; max-width:900px;">

    <div class="form-row">

        <label>요청 창고</label>

        <input type="text"
               
               value="<%=HtmlUtil.escape(StorageUtil.label(storage.getStorage_name(), storage.getStorage_id()))%>"
               readonly>

    </div>

    <div class="form-row">

        <label>요청자</label>

        <input type="text"
               value="<%=HtmlUtil.escape(loginUserId)%>"
               readonly>

    </div>

    <form name="orderForm"
          method="post"
          action="orderSavePro.jsp"
          onsubmit="return checkOrderForm();">

        <input type="hidden" name="mode" value="<%=mode%>">


        <% if(mode.equals("insert")) { %>
            <div class="form-row">
                <label>발주 상품 <span class="required-mark" aria-hidden="true">*</span></label>
                <select name="product_id" required>
                    <option value="">
                        -- 발주할 상품 선택 --
                    </option>
                    <% for(ProductBean p : productList) { %>

                        <option value="<%=p.getProduct_id()%>">

                            <%=HtmlUtil.escape(p.getProduct_name())%>

                            /

                            <%=HtmlUtil.escape(p.getBrand())%>

                            /

                            <%=HtmlUtil.escape(p.getModel_code())%>

                            /

                            <%=p.getShoe_size()%>mm

                            /

                            <%=HtmlUtil.escape(p.getColor())%>

                            /

                            SKU: <%=HtmlUtil.escape(p.getSku_code())%>

                            /

                            공급업체 ID: <%=p.getSupply_id()%>

                        </option>
                    <% } %>
                </select>
            </div>
            <% if(productList.isEmpty()) { %>
                <p>현재 발주 가능한 상품이 없습니다.</p>
            <% } %>
            <div class="form-row">
                <label>발주 수량 <span class="required-mark" aria-hidden="true">*</span></label>
                <input type="number"
                       name="order_quantity"
                       min="1"
                       step="1"
                       required>
            </div>
            <p>
                공급업체, 담당 창고, 발주 단가는 서버에서 상품 및 로그인 사용자의 정보를 기준으로 확인해 저장합니다.
            </p>
        <% } else { %>
            <input type="hidden"
                   name="po_id"
                   value="<%=order.getPo_id()%>">

            <div class="form-row">
                <label>발주 번호</label>
                <input type="text"
                       value="<%=order.getPo_id()%>"
                       readonly>
            </div>

            <div class="form-row">
                <label>발주 상품</label>
                <input type="text"
                       value="<%=HtmlUtil.escape(selectedProduct.getProduct_name())%> / <%=HtmlUtil.escape(selectedProduct.getSku_code())%>"
                       readonly>
            </div>

            <div class="form-row">
                <label>발주 상태</label>
                <input type="text"
                       value="<%=HtmlUtil.escape(order.getOrder_status())%>"
                       readonly>
            </div>

            <div class="form-row">
                <label>현재 발주 수량</label>
                <input type="text"
                       value="<%=order.getOrder_quantity()%>"
                       readonly>
            </div>

            <div class="form-row">
                <label>변경할 발주 수량 <span class="required-mark" aria-hidden="true">*</span></label>
                <input type="number"
                       name="order_quantity"
                       min="1"
                       step="1"
                       value="<%=order.getOrder_quantity()%>"
                       required>
            </div>

            <p>
                상품, 공급업체, 창고, 발주 당시 단가는 변경할 수 없습니다.
            </p>

        <% } %>

        <div style="display:flex; gap:8px; justify-content:flex-end; margin-top:16px;">
            <a href="<%=mode.equals("update")
                ? "orderDetail.jsp?po_id=" + poId
                : "orderList.jsp"%>"
               class="btn line">

                취소

            </a>
            <button type="submit"
                    class="btn"
                    <%= (mode.equals("insert") && productList.isEmpty())
                        ? "disabled"
                        : "" %>>
                <%=mode.equals("insert") ? "발주 요청" : "수량 수정"%>
            </button>
        </div>
    </form>
</div>
<%@ include file="/common/bottom.jsp" %>
<%
} else {
%>
<script>
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<%
}
%>