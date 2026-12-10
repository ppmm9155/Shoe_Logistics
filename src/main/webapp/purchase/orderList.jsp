<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="common.AuthCheck" %>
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

String loginUserId = (String)session.getAttribute("user_id");

int permission = 0;
String msg = null;
String url = request.getContextPath() + "/common/dashboard.jsp";

// 로그인 및 권한 확인
if(loginUserId == null || loginUserId.trim().equals("")) {
    msg = "로그인이 필요합니다.";
    url = request.getContextPath() + "/user/login.jsp";

} else if(AuthCheck.hasPermission(loginUserId, 1)) {
    permission = 1;

} else if(AuthCheck.hasPermission(loginUserId, 2)) {
    permission = 2;

} else if(AuthCheck.hasPermission(loginUserId, 3)) {
    permission = 3;

} else {
    msg = "발주를 조회할 권한이 없습니다.";
}

// 화면 모드(schedule: 납품 일정 메뉴 진입) 및 검색 조건
String view = request.getParameter("view");
boolean isScheduleView = "schedule".equals(view);

String keyword = request.getParameter("keyword");
String status = request.getParameter("status");
String startDate = request.getParameter("startDate");
String endDate = request.getParameter("endDate");
String expectedStartDate = request.getParameter("expectedStartDate");
String expectedEndDate = request.getParameter("expectedEndDate");
boolean delayedOnly = "Y".equals(request.getParameter("delayedOnly"));

if(keyword == null) keyword = "";
if(status == null) status = "";
if(startDate == null) startDate = "";
if(endDate == null) endDate = "";
if(expectedStartDate == null) expectedStartDate = "";
if(expectedEndDate == null) expectedEndDate = "";

// 상태값 확인
if(!status.equals("") && !status.equals("REQUESTED")
        && !status.equals("APPROVED")
        && !status.equals("PREPARING")
        && !status.equals("SHIPPED")
        && !status.equals("RECEIVED")
        && !status.equals("REJECTED")
        && !status.equals("CANCELLED")) {
    status = "";
}

// 날짜 유효성 검사 (요청일 및 납품 예정일)
if(msg == null) {
    try {
        if(!startDate.equals("") && !endDate.equals("")) {
            if(LocalDate.parse(startDate).isAfter(LocalDate.parse(endDate))) {
                msg = "요청일 검색 시작일은 종료일보다 늦을 수 없습니다.";
            }
        } else {
            if(!startDate.equals("")) LocalDate.parse(startDate);
            if(!endDate.equals("")) LocalDate.parse(endDate);
        }

        if(msg == null) {
            if(!expectedStartDate.equals("") && !expectedEndDate.equals("")) {
                if(LocalDate.parse(expectedStartDate).isAfter(LocalDate.parse(expectedEndDate))) {
                    msg = "납품 예정일 검색 시작일은 종료일보다 늦을 수 없습니다.";
                }
            } else {
                if(!expectedStartDate.equals("")) LocalDate.parse(expectedStartDate);
                if(!expectedEndDate.equals("")) LocalDate.parse(expectedEndDate);
            }
        }
    } catch(DateTimeParseException e) {
        msg = "올바른 검색 날짜를 입력하세요.";
    }

    if(msg != null) {
        url = isScheduleView ? "orderList.jsp?view=schedule" : "orderList.jsp";
    }
}

if(msg == null) {
    request.setAttribute("pageTitle", isScheduleView ? "납품 일정" : "발주 목록");

    PurchaseOrderDAO orderDAO = PurchaseOrderDAO.getInstance();
    ProductDAO productDAO = ProductDAO.getInstance();
    SupplierDAO supplierDAO = SupplierDAO.getInstance();
    StorageDAO storageDAO = StorageDAO.getInstance();

    // 권한별 조회 범위가 적용된 상태별 발주 건수
    Map<String, Integer> statusCounts = orderDAO.getOrderStatusCounts(loginUserId);

    // 발주 목록 조회 (납품 예정일 검색 및 지연 필터 포함)
    ArrayList<PurchaseOrderBean> orderList =
        orderDAO.getOrderList(loginUserId, keyword, status,
                startDate, endDate, expectedStartDate, expectedEndDate,
                delayedOnly, isScheduleView);

    if(orderList == null) {
        orderList = new ArrayList<PurchaseOrderBean>();
    }

    String baseListUrl = isScheduleView ? "orderList.jsp?view=schedule" : "orderList.jsp";
    String statusLinkPrefix = isScheduleView ? "orderList.jsp?view=schedule&amp;status=" : "orderList.jsp?status=";
    LocalDate today = LocalDate.now();
%>
<%@ include file="/common/top.jsp" %>

<h2><%= isScheduleView ? "납품 일정 조회" : "발주 목록" %></h2>

<div class="form-box" style="margin-bottom: 12px;">
    <strong>상태별 현황:</strong>
    <a href="<%=baseListUrl%>" class="btn line">전체 (<%=statusCounts.get("ALL")%>)</a>
    <a href="<%=statusLinkPrefix%>REQUESTED" class="btn line">요청 (<%=statusCounts.get("REQUESTED")%>)</a>
    <a href="<%=statusLinkPrefix%>APPROVED" class="btn line">승인 (<%=statusCounts.get("APPROVED")%>)</a>
    <a href="<%=statusLinkPrefix%>PREPARING" class="btn line">준비 (<%=statusCounts.get("PREPARING")%>)</a>
    <a href="<%=statusLinkPrefix%>SHIPPED" class="btn line">발송 (<%=statusCounts.get("SHIPPED")%>)</a>
    <a href="<%=statusLinkPrefix%>RECEIVED" class="btn line">입고완료 (<%=statusCounts.get("RECEIVED")%>)</a>
    <a href="<%=statusLinkPrefix%>REJECTED" class="btn line">반려/거절 (<%=statusCounts.get("REJECTED")%>)</a>
    <a href="<%=statusLinkPrefix%>CANCELLED" class="btn line">취소/종료 (<%=statusCounts.get("CANCELLED")%>)</a>
</div>

<form method="get" action="orderList.jsp" class="toolbar">
    <% if(isScheduleView) { %>
        <input type="hidden" name="view" value="schedule">
    <% } %>

    <input type="text" name="keyword"
           value="<%=HtmlUtil.escape(keyword)%>"
           placeholder="발주번호 / 상품명 / SKU / 업체 / 창고">

    <select name="status">
        <option value="">전체 상태</option>
        <option value="REQUESTED" <%= "REQUESTED".equals(status) ? "selected" : "" %>>발주 요청</option>
        <option value="APPROVED" <%= "APPROVED".equals(status) ? "selected" : "" %>>승인</option>
        <option value="PREPARING" <%= "PREPARING".equals(status) ? "selected" : "" %>>상품 준비</option>
        <option value="SHIPPED" <%= "SHIPPED".equals(status) ? "selected" : "" %>>발송</option>
        <option value="RECEIVED" <%= "RECEIVED".equals(status) ? "selected" : "" %>>입고 완료</option>
        <option value="REJECTED" <%= "REJECTED".equals(status) ? "selected" : "" %>>반려 / 공급 불가</option>
        <option value="CANCELLED" <%= "CANCELLED".equals(status) ? "selected" : "" %>>취소 / 종료</option>
    </select>

    <label>요청일</label>
    <input type="date" name="startDate" value="<%=HtmlUtil.escape(startDate)%>">
    <span>~</span>
    <input type="date" name="endDate" value="<%=HtmlUtil.escape(endDate)%>">

    <label>납품 예정일</label>
    <input type="date" name="expectedStartDate" value="<%=HtmlUtil.escape(expectedStartDate)%>">
    <span>~</span>
    <input type="date" name="expectedEndDate" value="<%=HtmlUtil.escape(expectedEndDate)%>">

    <label>
        <input type="checkbox" name="delayedOnly" value="Y" <%= delayedOnly ? "checked" : "" %>>
        예정일 경과(지연)만
    </label>

    <button type="submit" class="btn line">검색</button>
    <a href="<%=baseListUrl%>" class="btn line">초기화</a>

    <% if(permission == 3) { %>
        <a href="orderForm.jsp?mode=insert" class="btn">
            + 발주 요청
        </a>
    <% } %>
</form>

<p>
    조회된 발주 <strong><%=orderList.size()%></strong>건
</p>

<table border="1" width="100%">
    <thead>
        <tr>
            <th>발주번호</th>
            <th>상품</th>
            <th>공급업체</th>
            <th>담당 창고</th>
            <th>수량</th>
            <th>발주 단가</th>
            <th>요청일</th>
            <th>납품 예정일</th>
            <th>상태</th>
        </tr>
    </thead>

    <tbody>
    <% if(orderList.isEmpty()) { %>
        <tr>
            <td colspan="9" align="center">
                조회된 발주 내역이 없습니다.
            </td>
        </tr>
    <% } else {
        for(PurchaseOrderBean order : orderList) {
            ProductBean product = productDAO.getProduct(order.getProduct_id());
            SupplierBean supplier = supplierDAO.getSupplier(order.getSupply_id());
            StorageBean storage = storageDAO.getStorage(order.getStorage_id());

            String productName = product != null ? product.getProduct_name() : "상품#" + order.getProduct_id();
            String skuCode = product != null ? product.getSku_code() : "-";
            String supplierName = supplier != null ? supplier.getSupply_name() : "업체#" + order.getSupply_id();
            String storageName = storage != null ? storage.getStorage_name() : "창고#" + order.getStorage_id();

            String requestedAt = order.getRequested_at() != null
                ? new SimpleDateFormat("yyyy-MM-dd HH:mm").format(order.getRequested_at())
                : "-";

            String expectedAt = "미정";
            boolean isDelayed = false;
            if(order.getExpected_at() != null) {
                LocalDate expDate = order.getExpected_at().toLocalDateTime().toLocalDate();
                expectedAt = expDate.toString();
                String st = order.getOrder_status();
                if(expDate.isBefore(today) && ("APPROVED".equals(st) || "PREPARING".equals(st) || "SHIPPED".equals(st))) {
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
            <td><%=HtmlUtil.escape(supplierName)%></td>
            <td><%=HtmlUtil.escape(storageName)%></td>
            <td><%=order.getOrder_quantity()%></td>
            <td>
                <%=order.getOrder_unit_price() != null
                    ? String.format("%,d원", order.getOrder_unit_price())
                    : "미정"%>
            </td>
            <td><%=requestedAt%></td>
            <td>
                <%=expectedAt%>
                <% if(isDelayed) { %>
                    <strong style="color: #c62828;">(지연)</strong>
                <% } %>
            </td>
            <td><%=HtmlUtil.escape(order.getOrder_status())%></td>
        </tr>
    <%  }
       } %>
    </tbody>
</table>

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