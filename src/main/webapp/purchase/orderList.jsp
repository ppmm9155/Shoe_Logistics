<%@page import="common.DateUtil"%>
<%@page import="common.OrderStatusUtil"%>
<%@ page import="common.SupplierUtil" %>
<%@ page import="common.StorageUtil" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Map" %>
<%@ page import="common.AuthCheck" %>
<%@ page import="common.Paging" %>
<%@ page import="common.HtmlUtil" %>
<%@ page import="purchase.bean.PurchaseOrderBean" %>
<%@ page import="purchase.dao.PurchaseOrderDAO" %>
<%@ page import="masterdata.bean.ProductBean" %>
<%@ page import="masterdata.bean.SupplierBean" %>
<%@ page import="masterdata.bean.StorageBean" %>
<%@ page import="masterdata.dao.ProductDAO" %>
<%@ page import="masterdata.dao.SupplierDAO" %>
<%@ page import="masterdata.dao.StorageDAO" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.format.DateTimeParseException" %>

<%
request.setCharacterEncoding("UTF-8");

String loginUserId = (String) session.getAttribute("user_id");

int permission = 0;
String msg = null;
String url = request.getContextPath() + "/common/dashboard.jsp";

// 로그인 및 권한 확인
if (loginUserId == null || loginUserId.trim().equals("")) {

    msg = "로그인이 필요합니다.";
    url = request.getContextPath() + "/user/login.jsp";

} else if (AuthCheck.hasPermission(loginUserId, 1)) {
    permission = 1;

} else if (AuthCheck.hasPermission(loginUserId, 2)) {
    permission = 2;

} else if (AuthCheck.hasPermission(loginUserId, 3)) {
    permission = 3;

} else {
    msg = "발주를 조회할 권한이 없습니다.";
}

// 발주 정렬 및 검색 조건
String view = request.getParameter("view");
boolean scheduleSort = "schedule".equals(view);

String keyword = request.getParameter("keyword");
String status = request.getParameter("status");
String startDate = request.getParameter("startDate");
String endDate = request.getParameter("endDate");

String expectedStartDate = request.getParameter("expectedStartDate");
String expectedEndDate = request.getParameter("expectedEndDate");

boolean delayedOnly = "Y".equals(request.getParameter("delayedOnly"));

if (keyword == null) keyword = "";
if (status == null) status = "";
if (startDate == null) startDate = "";
if (endDate == null) endDate = "";
if (expectedStartDate == null) expectedStartDate = "";
if (expectedEndDate == null) expectedEndDate = "";

// 상태값 확인
if (!status.equals("") &&
    !status.equals("REQUESTED") &&
    !status.equals("APPROVED") &&
    !status.equals("PREPARING") &&
    !status.equals("SHIPPED") &&
    !status.equals("RECEIVED") &&
    !status.equals("REJECTED") &&
    !status.equals("CANCELLED") &&
    !status.equals("DELIVERY_PENDING")) {

    status = "";
}

//날짜 오류 발생 시 이동할 주소
String dateErrorUrl = request.getContextPath() + "/purchase/orderList.jsp";

if (scheduleSort) {
 dateErrorUrl += "?view=schedule";
}

//요청일 및 납품 예정일 검색 조건 확인
if (msg == null) {
 try {
     if (!startDate.equals("")) {
         LocalDate.parse(startDate);
     }
     if (!endDate.equals("")) {
         LocalDate.parse(endDate);
     }
     if (!startDate.equals("") && !endDate.equals("")) {
         if (LocalDate.parse(startDate).isAfter(LocalDate.parse(endDate))) {
             msg = "요청일 검색 시작일은 종료일보다 늦을 수 없습니다.";
             url = dateErrorUrl;
         }
     }
     if (msg == null) {
         if (!expectedStartDate.equals("")) {
             LocalDate.parse(expectedStartDate);
         }
         if (!expectedEndDate.equals("")) {
             LocalDate.parse(expectedEndDate);
         }
         if (!expectedStartDate.equals("") && !expectedEndDate.equals("")) {
             if (LocalDate.parse(expectedStartDate)
                     .isAfter(LocalDate.parse(expectedEndDate))) {

                 msg = "납품 예정일 검색 시작일은 종료일보다 늦을 수 없습니다.";
                 url = dateErrorUrl;
             }
         }
     }
 } catch (DateTimeParseException e) {
     msg = "올바른 검색 날짜를 입력하세요.";
     url = dateErrorUrl;
 }
}

// 관리자 공급업체별 거래 이력 조회 조건
Long filterSupplyId = null;
SupplierBean filterSupplier = null;

String supplyIdParam = request.getParameter("supply_id");

// 관리자에게만 업체별 검색 조건 적용
if (msg == null && permission == 1
        && supplyIdParam != null
        && !supplyIdParam.trim().equals("")) {
    try {
        long parsedSupplyId = Long.parseLong(supplyIdParam.trim());

        if (parsedSupplyId <= 0) {
            msg = "공급업체 번호를 확인해 주세요.";
            url = request.getContextPath() + "/masterdata/supplierList.jsp";
        } else {
            filterSupplier =
                SupplierDAO.getInstance().getSupplier(parsedSupplyId);
            if (filterSupplier == null) {
                msg = "공급업체 정보를 찾을 수 없습니다.";
                url = request.getContextPath() + "/masterdata/supplierList.jsp";
            } else {
                filterSupplyId = Long.valueOf(parsedSupplyId);
            }
        }
    } catch (NumberFormatException e) {
        msg = "올바르지 않은 공급업체 번호입니다.";
        url = request.getContextPath() + "/masterdata/supplierList.jsp";
    }
}

if (msg == null) {

    request.setAttribute("pageTitle",
        filterSupplier != null
            ? filterSupplier.getSupply_name() + " 거래 이력"
            : "발주 관리");

    PurchaseOrderDAO orderDAO = PurchaseOrderDAO.getInstance();

    ProductDAO productDAO = ProductDAO.getInstance();

    SupplierDAO supplierDAO = SupplierDAO.getInstance();

    StorageDAO storageDAO = StorageDAO.getInstance();

    // 권한별 조회 범위가 적용된 상태별 발주 건수
    Map<String, Integer> statusCounts =
        orderDAO.getOrderStatusCounts(loginUserId, filterSupplyId);

    // 발주 목록 조회
    // 거래 이력, 납품 예정일 검색 및 지연 필터 통합
    int orderCount = orderDAO.getOrderCount(loginUserId, keyword, status, startDate, endDate,
        filterSupplyId, expectedStartDate, expectedEndDate, delayedOnly);
    Paging orderPaging = new Paging(request.getParameter("pageNum"), orderCount);

    ArrayList<PurchaseOrderBean> orderList = orderCount < 0 ? null :
        orderDAO.getOrderList(
            loginUserId,
            keyword,
            status,
            startDate,
            endDate,
            filterSupplyId,
            expectedStartDate,
            expectedEndDate,
            delayedOnly,
            scheduleSort,
            orderPaging.getStartRow(), orderPaging.getEndRow()
        );

    boolean orderQueryError = orderList == null;
    if (orderQueryError) {
        orderList = new ArrayList<PurchaseOrderBean>();
    } else {
        request.setAttribute("paging", orderPaging);
    }

    // 초기화 주소 구성
    String baseListUrl = "orderList.jsp";

    if (scheduleSort) {
        baseListUrl += "?view=schedule";
    }

    if (permission == 1 && filterSupplyId != null) {

        baseListUrl += (baseListUrl.contains("?") ? "&amp;" : "?")
                     + "supply_id=" + filterSupplyId;
    }

    // 상태별 건수 링크 주소 구성
    String statusLinkPrefix = "orderList.jsp?";

    if (scheduleSort) {
        statusLinkPrefix += "view=schedule&amp;";
    }

    if (permission == 1 && filterSupplyId != null) {
        statusLinkPrefix += "supply_id=" + filterSupplyId + "&amp;";
    }

    statusLinkPrefix += "status=";

    LocalDate today = LocalDate.now();
%>

<%@ include file="/common/top.jsp" %>

<% if (permission == 1 && filterSupplier != null) { %>

    <h2>
        <%=HtmlUtil.escape(SupplierUtil.label(filterSupplier.getSupply_name(), filterSupplier.getSupply_id()))%>
        거래 이력
    </h2>

<% } else if (permission == 2) { %>

    <h2>내 업체 발주 및 거래 이력</h2>

<% } else { %>

    <h2>발주 관리</h2>

<% } %>

<!-- 상태별 발주 건수 -->
<div class="form-box" style="margin-bottom: 12px;">

    <strong>상태별 현황:</strong>

    <a href="<%=baseListUrl%>" class="<%="".equals(status) ? "btn" : "btn line"%>">
        전체 (<%=statusCounts.get("ALL")%>)
    </a>

    <a href="<%=statusLinkPrefix%>REQUESTED" class="<%="REQUESTED".equals(status) ? "btn" : "btn line"%>">
        <%=OrderStatusUtil.getStatusName("REQUESTED")%> (<%=statusCounts.get("REQUESTED")%>)
    </a>

    <a href="<%=statusLinkPrefix%>APPROVED" class="<%="APPROVED".equals(status) ? "btn" : "btn line"%>">
        <%=OrderStatusUtil.getStatusName("APPROVED")%> (<%=statusCounts.get("APPROVED")%>)
    </a>

    <a href="<%=statusLinkPrefix%>PREPARING" class="<%="PREPARING".equals(status) ? "btn" : "btn line"%>">
        <%=OrderStatusUtil.getStatusName("PREPARING")%> (<%=statusCounts.get("PREPARING")%>)
    </a>

    <% if("DELIVERY_PENDING".equals(status)){ %>
        <a href="<%=statusLinkPrefix%>DELIVERY_PENDING" class="btn">배송 처리 대기</a>
    <% } %>

    <a href="<%=statusLinkPrefix%>SHIPPED" class="<%="SHIPPED".equals(status) ? "btn" : "btn line"%>">
        <%=OrderStatusUtil.getStatusName("SHIPPED")%> (<%=statusCounts.get("SHIPPED")%>)
    </a>

    <a href="<%=statusLinkPrefix%>RECEIVED" class="<%="RECEIVED".equals(status) ? "btn" : "btn line"%>">
        <%=OrderStatusUtil.getStatusName("RECEIVED")%> (<%=statusCounts.get("RECEIVED")%>)
    </a>

    <a href="<%=statusLinkPrefix%>REJECTED" class="<%="REJECTED".equals(status) ? "btn" : "btn line"%>">
        <%=OrderStatusUtil.getStatusName("REJECTED")%> (<%=statusCounts.get("REJECTED")%>)
    </a>

    <a href="<%=statusLinkPrefix%>CANCELLED" class="<%="CANCELLED".equals(status) ? "btn" : "btn line"%>">
        <%=OrderStatusUtil.getStatusName("CANCELLED")%> (<%=statusCounts.get("CANCELLED")%>)
    </a>

</div>

<!-- 발주 검색 -->
<form method="get" action="orderList.jsp" class="toolbar" style="flex-wrap: wrap; align-items: center;">

    <% if (permission == 1 && filterSupplyId != null) { %>
        <input type="hidden" name="supply_id"
            value="<%=filterSupplyId%>">
    <% } %>

    <input type="text" name="keyword"
        value="<%=HtmlUtil.escape(keyword)%>"
        placeholder="발주번호 / 상품명 / SKU / 업체 / 창고">

    <select name="status">

        <option value="">전체 상태</option>

        <option value="REQUESTED"
            <%="REQUESTED".equals(status) ? "selected" : ""%>>
            <%=OrderStatusUtil.getStatusName("REQUESTED")%>
        </option>

        <option value="APPROVED"
            <%="APPROVED".equals(status) ? "selected" : ""%>>
            <%=OrderStatusUtil.getStatusName("APPROVED")%>
        </option>

        <option value="PREPARING"
            <%="PREPARING".equals(status) ? "selected" : ""%>>
            <%=OrderStatusUtil.getStatusName("PREPARING")%>
        </option>

        <option value="DELIVERY_PENDING"
            <%="DELIVERY_PENDING".equals(status) ? "selected" : ""%>>
            배송 처리 대기
        </option>

        <option value="SHIPPED"
            <%="SHIPPED".equals(status) ? "selected" : ""%>>
            <%=OrderStatusUtil.getStatusName("SHIPPED")%>
        </option>

        <option value="RECEIVED"
            <%="RECEIVED".equals(status) ? "selected" : ""%>>
            <%=OrderStatusUtil.getStatusName("RECEIVED")%>
        </option>

        <option value="REJECTED"
            <%="REJECTED".equals(status) ? "selected" : ""%>>
            <%=OrderStatusUtil.getStatusName("REJECTED")%>
        </option>

        <option value="CANCELLED"
            <%="CANCELLED".equals(status) ? "selected" : ""%>>
            <%=OrderStatusUtil.getStatusName("CANCELLED")%>
        </option>

    </select>

    <label for="orderSort">정렬 기준</label>

    <select name="view" id="orderSort">
        <option value="" <%=!scheduleSort ? "selected" : ""%>>
            발주 요청일 최신순
        </option>
        <option value="schedule" <%=scheduleSort ? "selected" : ""%>>
            납품 예정일 빠른순
        </option>
    </select>

    <label>요청일</label>

    <input type="date" name="startDate"
        value="<%=HtmlUtil.escape(startDate)%>">

    <span>~</span>

    <input type="date" name="endDate"
        value="<%=HtmlUtil.escape(endDate)%>">

    <label>납품 예정일</label>

    <input type="date" name="expectedStartDate"
        value="<%=HtmlUtil.escape(expectedStartDate)%>">

    <span>~</span>

    <input type="date" name="expectedEndDate"
        value="<%=HtmlUtil.escape(expectedEndDate)%>">

    <label>
        <input type="checkbox" name="delayedOnly" value="Y"
            <%= delayedOnly ? "checked" : "" %>>
        예정일 경과(지연)만
    </label>

    <button type="submit" class="btn">검색</button>

    <a href="<%=baseListUrl%>" class="btn line">초기화</a>

    <% if (permission == 3) { %>
        <a href="orderForm.jsp?mode=insert" class="btn toolbar-register">
            + 발주 요청
        </a>
    <% } %>

</form>

<p class="list-count">조회 결과 <strong><%=orderQueryError ? 0 : orderCount%></strong>건</p>

<div class="list-table-wrap">
<table class="list-table">

    <thead>
        <tr>
            <th>발주번호</th>
            <th>상품</th>
            <th>공급업체</th>
            <th>담당 창고</th>
            <th class="num-cell">수량 (켤레)</th>
            <th class="num-cell">발주 단가</th>
            <th>요청일</th>
            <th>납품 예정일</th>
            <th>상태</th>
        </tr>
    </thead>

    <tbody>
    <% if (orderList.isEmpty()) { %>

        <tr>
            <td colspan="9" align="center">
                조회된 발주 내역이 없습니다.
            </td>
        </tr>
    <% } else {

        for (PurchaseOrderBean order : orderList) {

            ProductBean product =
                productDAO.getProduct(order.getProduct_id());

            SupplierBean supplier =
                supplierDAO.getSupplier(order.getSupply_id());

            StorageBean storage =
                storageDAO.getStorage(order.getStorage_id());

            String productName =
                product != null
                    ? product.getProduct_name()
                    : "상품#" + order.getProduct_id();

            String skuCode =
                product != null
                    ? product.getSku_code()
                    : "-";

            String supplierName =
                supplier != null
                    ? supplier.getSupply_name()
                    : "공급업체";

            String storageName =
                storage != null
                    ? storage.getStorage_name()
                    : "창고";

            String requestedAt =
                order.getRequested_at() != null
                    ? DateUtil.dateTime(order.getRequested_at())
                    : "-";

            String expectedAt = "미정";

            boolean isDelayed = false;

            if (order.getExpected_at() != null) {

                LocalDate expDate =
                    order.getExpected_at()
                        .toLocalDateTime()
                        .toLocalDate();

                expectedAt = expDate.toString();

                String st = order.getOrder_status();

                if (expDate.isBefore(today) &&
                    ("APPROVED".equals(st) ||
                     "PREPARING".equals(st) ||
                     "SHIPPED".equals(st))) {

                    isDelayed = true;
                }
            }
    %>
        <tr>

            <td>
                <a href="orderDetail.jsp?po_id=<%=order.getPo_id()%>">
                    <%=order.getPo_id()%>
                </a>
            </td>

            <td>
                <%=HtmlUtil.escape(productName)%><br>
                <small><%=HtmlUtil.escape(skuCode)%></small>
            </td>

            <td>
                <span class="<%=permission == 3 ? "supplier-label " + SupplierUtil.colorClass(order.getSupply_id()) : ""%>"><%=HtmlUtil.escape(SupplierUtil.label(supplierName, order.getSupply_id()))%></span>
            </td>

            <td>
                <span class="<%=permission != 3 ? "storage-label " + StorageUtil.colorClass(order.getStorage_id()) : ""%>"><%=HtmlUtil.escape(StorageUtil.label(storageName, order.getStorage_id()))%></span>
            </td>

            <td class="num-cell">
                <%=String.format("%,d", order.getOrder_quantity())%>
            </td>

            <td class="num-cell">
                <%=order.getOrder_unit_price() != null
                    ? String.format("%,d원", order.getOrder_unit_price())
                    : "미정"%>
            </td>

            <td>
                <%=requestedAt%>
            </td>

            <td>
                <%=expectedAt%>

                <% if (isDelayed) { %>
                    <strong style="color: #c62828;">(지연)</strong>
                <% } %>
            </td>

            <td>
                <span class="badge <%=OrderStatusUtil.getStatusClass(order.getOrder_status())%>"><%=HtmlUtil.escape(OrderStatusUtil.getStatusName(order.getOrder_status()))%></span>
            </td>
        </tr>
    <%
        }
    }
    %>
    </tbody>
</table>
</div>
<% if (orderQueryError) { %>
    <p>발주 목록 조회 중 오류가 발생했습니다.</p>
<% } %>
<jsp:include page="/common/paging.jsp" />
<%@ include file="/common/bottom.jsp" %>
<%
} else {
%>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<%
}
%>
