<%@ page import="common.StorageUtil" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="common.AuthCheck" %>
<%@ page import="common.HtmlUtil" %>
<%@ page import="user.bean.StorageManagerBean" %>
<%@ page import="user.dao.StorageManagerDAO" %>
<%@ page import="masterdata.bean.StorageBean" %>
<%@ page import="masterdata.dao.StorageDAO" %>
<%@ page import="inventory.bean.InventoryBean" %>
<%@ page import="inventory.dao.InventoryDAO" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%
    request.setCharacterEncoding("UTF-8");

    // 1. 로그인 및 창고 관리자(권한 3) 검사
    String user_id = (String) session.getAttribute("user_id");
    if (user_id == null || user_id.isBlank()) {
        response.sendRedirect(request.getContextPath() + "/user/login.jsp");
        return;
    }
    if (!AuthCheck.hasPermission(user_id, 3)) {
%>
<script type="text/javascript">
    alert("창고 관리자만 접근할 수 있습니다.");
    location.href = "<%= request.getContextPath() %>/common/dashboard.jsp";
</script>
<%
        return;
    }

    // 2. 로그인한 창고 관리자의 담당 창고 조회 
    StorageManagerBean managerBean = StorageManagerDAO.getInstance().getStorageManager(user_id);
    if (managerBean == null) {
%>
<script type="text/javascript">
    alert("배정된 담당 창고가 없습니다. 관리자에게 문의하세요.");
    location.href = "<%= request.getContextPath() %>/common/dashboard.jsp";
</script>
<%
        return;
    }

    long storage_id = managerBean.getStorage_id();
    StorageBean storageBean = StorageDAO.getInstance().getStorage(storage_id);
    String storageName = (storageBean != null) ? storageBean.getStorage_name() : ("창고 #" + storage_id);

    // 3. 담당 창고의 현재 재고 목록 조회
    ArrayList<InventoryBean> invenList = InventoryDAO.getInstance().selectInvenByStorage(String.valueOf(storage_id));

    // 중복 제출 방지용 토큰
    String outboundToken = String.valueOf(System.currentTimeMillis());
    session.setAttribute("outboundToken", outboundToken);

    request.setAttribute("pageTitle", "출고 등록");
%>
<%@ include file="/common/top.jsp" %>

<h2>출고 등록</h2>

<div class="form-box">
    <form name="outboundForm" method="post" action="outboundConfirmPro.jsp" onsubmit="return validateOutboundForm();">
        <input type="hidden" name="outboundToken" value="<%= outboundToken %>">
        <input type="hidden" name="storage_id" value="<%= storage_id %>">

        <div class="form-row">
            <label>담당 창고</label>
            <input type="text" value="<%=HtmlUtil.escape(StorageUtil.label(storageBean != null ? storageName : "창고", storage_id))%>" readonly>
        </div>

        <div class="form-row">
            <label for="product_id">출고 상품 <span class="required-mark" aria-hidden="true">*</span></label>
            <select name="product_id" id="product_id" onchange="updateStockInfo()">
                <option value="">-- 출고할 상품을 선택하세요 --</option>
                <%
                    if (invenList != null) {
                        for (InventoryBean item : invenList) {
                            boolean hasStock = item.getQuantity() > 0;
                %>
                <option value="<%= item.getProduct_id() %>"
                        data-qty="<%= item.getQuantity() %>"
                        <%= !hasStock ? "disabled" : "" %>>
                    [<%= item.getProduct_id() %>] <%= HtmlUtil.escape(item.getProduct_name()) %> (보유: <%= item.getQuantity() %>켤레)<%= !hasStock ? " - 재고없음" : "" %>
                </option>
                <%
                        }
                    }
                %>
            </select>
        </div>

        <div class="form-row">
            <label for="current_qty">현재 보유 재고</label>
            <input type="text" id="current_qty" value="-" readonly>
        </div>

        <div class="form-row">
            <label for="outbound_quantity">출고 수량 <span class="required-mark" aria-hidden="true">*</span></label>
            <input type="number" name="outbound_quantity" id="outbound_quantity" min="1" placeholder="1 이상의 수량(켤레)">
        </div>

        <div class="form-row">
            <label for="destination">출고 목적지 <span class="required-mark" aria-hidden="true">*</span></label>
            <input type="text" name="destination" id="destination" maxlength="250" placeholder="예: 강남 매장">
        </div>

        <div class="form-row">
            <label for="reason">출고 사유 <span class="required-mark" aria-hidden="true">*</span></label>
            <textarea name="reason" id="reason" rows="3" maxlength="250" placeholder="예: 매장 재고 보충"></textarea>
        </div>

        <div class="toolbar" style="margin-top: 16px;">
            <button type="submit" class="btn">출고 확정</button>
            <a href="<%= request.getContextPath() %>/inventory/inventoryList.jsp" class="btn line">재고 목록</a>
        </div>
    </form>
</div>

<script src="<%= request.getContextPath() %>/assets/js/validation.js"></script>
<script type="text/javascript">
    function updateStockInfo() {
        var select = document.getElementById("product_id");
        var opt = select.options[select.selectedIndex];
        var qty = opt.getAttribute("data-qty");
        var currentInput = document.getElementById("current_qty");
        var outInput = document.getElementById("outbound_quantity");

        if (qty !== null && qty !== "") {
            currentInput.value = qty + " 켤레";
            outInput.max = qty;
        } else {
            currentInput.value = "-";
            outInput.removeAttribute("max");
        }
    }

    function validateOutboundForm() {
        var form = document.outboundForm;
        if (!optionCheck(form.product_id, "출고 상품")) return false;
        if (!checkRequired(form.outbound_quantity, "출고 수량")) return false;
        if (!checkNumber(form.outbound_quantity, "출고 수량")) return false;
        if (!biggerThanZero(form.outbound_quantity, "출고 수량")) return false;

        var opt = form.product_id.options[form.product_id.selectedIndex];
        var currentQty = parseInt(opt.getAttribute("data-qty"), 10);
        var outQty = parseInt(form.outbound_quantity.value.trim(), 10);

        if (outQty > currentQty) {
            alert("현재 보유 재고(" + currentQty + "켤레)보다 많이 출고할 수 없음.");
            form.outbound_quantity.focus();
            return false;
        }

        if (!checkRequired(form.destination, "출고 목적지")) return false;
        if (!checkMaxLength(form.destination, "출고 목적지", 250)) return false;
        if (!checkRequired(form.reason, "출고 사유")) return false;
        if (!checkMaxLength(form.reason, "출고 사유", 250)) return false;

        return confirm("출고 확정하실? 취소 못하는데?");
    }
</script>

<%@ include file="/common/bottom.jsp" %>