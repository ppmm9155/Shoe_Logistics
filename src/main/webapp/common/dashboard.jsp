<%@page import="java.util.HashMap"%>
<%@page import="inventory.dao.StockIODAO"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="user.bean.StorageManagerBean"%>
<%@page import="java.time.LocalDate"%>
<%@page import="java.util.Map"%>
<%@ page import="common.OrderStatusUtil" %>
<%@ page import="common.ActivityLogUtil" %>
<%@ page import="common.DashboardDAO" %>
<%@ page import="common.HtmlUtil" %>
<%@ page import="purchase.bean.PurchaseOrderBean" %>
<%@ page import="user.bean.UserBean" %>
<%@ page import="user.dao.UserDAO" %>
<%@ page import="user.bean.ActivityLogBean" %>
<%@ page import="user.dao.ActivityLogDAO" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

    // 로그인 확인
    String user_id = (String)session.getAttribute("user_id");

    if(user_id == null || user_id.isBlank()){
        response.sendRedirect(request.getContextPath()+"/user/login.jsp");
        return;
    }

    UserDAO udao = UserDAO.getInstance();
    UserBean user = udao.getUser(user_id);

    // 사용자 상태 및 권한 확인
    if(user == null || !"Y".equals(user.getStatus())
        || user.getPermission() < 1 || user.getPermission() > 3){
        response.sendError(403);
        return;
    }

    int permission = user.getPermission();

    String dashboardTitle = "";

    if(permission == 1){
        dashboardTitle = "전체 물류 운영 현황";
    }else if(permission == 3){
        dashboardTitle = "창고 운영 현황";
    }else if(permission == 2){
        dashboardTitle = "공급업체 운영 현황";
    }

    String contextPath = request.getContextPath();

    // 대시보드 DAO 호출
    DashboardDAO dao = DashboardDAO.getInstance();

    // 물류 진행 현황
    int orderCount = dao.getOrderCount(permission, user_id);
    int approveCount = dao.getApproveCount(permission, user_id);
    int shipmentCount = dao.getShipmentCount(permission, user_id);
    int stockInCount = dao.getStockInCount(permission, user_id);

    int stockOutCount = -1;

    // 관리자, 창고 관리자만 출고 조회
    if(permission != 2){
        stockOutCount = dao.getStockOutCount(permission, user_id);
    }

    // 공통 알림 건수
    int unreadCount = dao.getUnreadNotificationCount(user_id);

    // 처리 대기 업무
    int pendingOrderCount = orderCount;

    int unansweredInquiryCount = -1;
    int unresolvedIssueCount = -1;
    int pendingReceiptCount = -1;
    int pendingShipmentCount = -1;

    // 관리자
    if(permission == 1){

        unansweredInquiryCount =
            dao.getUnansweredInquiryCount(user_id);

        unresolvedIssueCount =
            dao.getUnresolvedIssueCount(permission, user_id);

    // 창고 관리자
    }else if(permission == 3){

        pendingReceiptCount =
            dao.getPendingReceiptCount(permission, user_id);

    // 공급업체
    }else if(permission == 2){

        pendingShipmentCount = approveCount;

        unresolvedIssueCount =
            dao.getUnresolvedIssueCount(permission, user_id);
    }

    // 최근 활동 및 업무 내역 조회
    ArrayList<ActivityLogBean> recentLogs = null;
    ArrayList<PurchaseOrderBean> recentOrders = null;

    if(permission == 1){

        ActivityLogDAO logDao = ActivityLogDAO.getInstance();

        recentLogs = logDao.getRecentActivityLogs(user_id);

    }else{

        recentOrders = dao.getRecentOrders(permission, user_id);
    }

    // 시간 출력 형식
    SimpleDateFormat logSdf = new SimpleDateFormat("MM-dd HH:mm");

 	// 물류 통계 분석
    Map<String, Long> statSummary = null;
    ArrayList dailyStats = null;

    long statStorageId = 0L;

    // 최근 30일
    String statEndDate = LocalDate.now().toString();
    String statStartDate = LocalDate.now().minusDays(29).toString();

    // 창고 관리자 소속 창고 확인
    if(permission == 3){
        StorageManagerBean smb = StorageManagerDAO.getInstance().getStorageManager(user_id);
        if(smb != null && smb.getStorage_id() > 0){
            statStorageId = smb.getStorage_id();
        }
    }

    // 관리자 및 창고 관리자 통계 조회
    if(permission == 1 || (permission == 3 && statStorageId > 0)){
        StockIODAO stockDao = StockIODAO.getInstance();
        statSummary = stockDao.getStatSummary(statStorageId, statStartDate, statEndDate);
        dailyStats = stockDao.getDailyIoStats(statStorageId, statStartDate, statEndDate);
    }

    // Chart.js 데이터 생성
    StringBuilder chartLabels = new StringBuilder("[");
    StringBuilder chartInData = new StringBuilder("[");
    StringBuilder chartOutData = new StringBuilder("[");

    if(dailyStats != null){
        for(int i = dailyStats.size() - 1; i >= 0; i--){
            HashMap row = (HashMap) dailyStats.get(i);
            if(chartLabels.length() > 1){
                chartLabels.append(",");
                chartInData.append(",");
                chartOutData.append(",");
            }

            chartLabels.append("\"")
                       .append(LocalDate.parse(String.valueOf(row.get("io_date"))))
                       .append("\"");

            chartInData.append(row.get("in_qty"));
            chartOutData.append(row.get("out_qty"));
        }
    }

    chartLabels.append("]");
    chartInData.append("]");
    chartOutData.append("]");
    
 	// 공급업체 전용 물류 통계
    Map<String, Long> supplierStats = null;
    if(permission == 2){
        supplierStats = dao.getSupplierStats(user_id);
    }
    request.setAttribute("pageTitle", "물류 대시보드");
%>

<%@ include file="/common/top.jsp" %>

<link rel="stylesheet"
    href="<%=contextPath%>/assets/css/dashboard.css">

<div class="dashboard">

    <!-- 상단 운영 현황 -->
    <div class="dashboard-header">

        <span>SHOE LOGISTICS SYSTEM</span>

        <h2><%=dashboardTitle%></h2>

        <p>
            <%=HtmlUtil.escape(user_id)%> 님,
            업무 현황입니다.
        </p>

    </div>

<!-- 물류 진행 현황 -->
<div class="dashboard-panel">

    <h3>물류 진행 현황</h3>

    <div class="dashboard-flow">

        <!-- 발주 -->
        <a href="<%=contextPath%>/purchase/orderList.jsp?status=REQUESTED" class="flow-item">

            <span>발주</span>
            <strong><%=orderCount == -1 ? "-" : orderCount%></strong>
            <small>건</small>
        </a>
        <span class="flow-arrow">→</span>

        <!-- 승인 -->
        <a href="<%=contextPath%>/purchase/orderList.jsp?status=DELIVERY_PENDING" class="flow-item">
            <span>승인·준비</span>
            <strong><%=approveCount == -1 ? "-" : approveCount%>
            </strong>
            <small>건</small>
        </a>
        <span class="flow-arrow">→</span>
        <!-- 배송 -->
        <a href="<%=contextPath%>/shipment/shipmentList.jsp?status=SHIPPING" class="flow-item">
            <span>배송 중</span>
            <strong><%=shipmentCount == -1 ? "-" : shipmentCount%></strong>
            <small>건</small>
        </a>
        <span class="flow-arrow">→</span>

        <!-- 입고 -->
        <a href="<%=contextPath%><%=permission == 2 ? "/purchase/orderList.jsp?status=RECEIVED"
                : "/inventory/stockHistory.jsp?io_type=IN"%>" class="flow-item">

            <span>입고 완료</span>
            <strong><%=stockInCount == -1 ? "-" : stockInCount%></strong>
            <small>건</small>
        </a>
        <!-- 관리자 및 창고 관리자만 출고 표시 -->
        <% if(permission != 2){ %>
            <span class="flow-arrow">→</span>
            <div class="flow-item">
                <span>출고</span>
                <strong><%=stockOutCount == -1 ? "-" : stockOutCount%></strong>
                <small>건</small>
            </div>
        <% } %>

    </div>

</div>

    <!-- 처리 대기 업무 -->
<div class="dashboard-panel">

    <h3>처리 대기 업무</h3>

    <% if(permission == 1){ %>

        <!-- 관리자 -->

        <a href="<%=contextPath%>/purchase/orderList.jsp?status=REQUESTED"
            class="dashboard-task">

            <span>발주 승인 대기</span>

            <strong>
                <%=pendingOrderCount == -1 ? "-" : pendingOrderCount%> 건 ›
            </strong>

        </a>

        <a href="<%=contextPath%>/user/inquiryList.jsp?status=PENDING"
    class="dashboard-task">

            <span>미답변 문의사항</span>

            <strong>
                <%=unansweredInquiryCount == -1 ? "-" : unansweredInquiryCount%> 건 ›
            </strong>

        </a>

       <a href="<%=contextPath%>/shipment/issueList.jsp?status=UNRESOLVED"
    class="dashboard-task">

            <span>미해결 업무 문제</span>

            <strong>
                <%=unresolvedIssueCount == -1 ? "-" : unresolvedIssueCount%> 건 ›
            </strong>

        </a>

    <% }else if(permission == 3){ %>

        <!-- 창고 관리자 -->

        <a href="<%=contextPath%>/purchase/orderList.jsp?status=REQUESTED"
            class="dashboard-task">

            <span>발주 승인 대기</span>

            <strong>
                <%=pendingOrderCount == -1 ? "-" : pendingOrderCount%> 건 ›
            </strong>

        </a>

        <a href="<%=contextPath%>/inventory/receiptList.jsp"
            class="dashboard-task">

            <span>입고 확인 대기</span>

            <strong>
                <%=pendingReceiptCount == -1 ? "-" : pendingReceiptCount%> 건 ›
            </strong>

        </a>

    <% }else if(permission == 2){ %>

        <!-- 공급업체 -->

        <a href="<%=contextPath%>/purchase/orderList.jsp?status=DELIVERY_PENDING"
            class="dashboard-task">

            <span>배송 처리 대기</span>

            <strong>
                <%=pendingShipmentCount == -1 ? "-" : pendingShipmentCount%> 건 ›
            </strong>

        </a>

        <a href="<%=contextPath%>/shipment/issueList.jsp?status=UNRESOLVED"
            class="dashboard-task">

            <span>미해결 업무 문제</span>

            <strong>
                <%=unresolvedIssueCount == -1 ? "-" : unresolvedIssueCount%> 건 ›
            </strong>

        </a>

    <% } %>

    <!-- 모든 권한 공통 -->

    <a href="<%=contextPath%>/shipment/notificationList.jsp?is_read=N"
    class="dashboard-task">

        <span>읽지 않은 알림</span>

        <strong>
            <%=unreadCount == -1 ? "-" : unreadCount%> 건 ›
        </strong>

    </a>

</div>

    <!-- 물류 통계 분석 -->
<div class="dashboard-panel">

    <% if(permission == 1 || permission == 3){ %>
        <div class="dashboard-panel-title">
            <h3>물류 통계 분석 (최근 30일)</h3>
            <a href="<%=contextPath%>/inventory/statistics.jsp">상세 통계 보기 ›</a>
        </div>
        <% if(statSummary != null){ %>
            <div class="dashboard-stat-grid">
                <div class="dashboard-stat-item">
                    <span>총 입고 수량</span>
                    <strong><%=statSummary.get("in_qty")%> 켤레</strong>
                </div>

                <div class="dashboard-stat-item">
                    <span>총 출고 수량</span>
                    <strong><%=statSummary.get("out_qty")%> 켤레</strong>
                </div>

                <div class="dashboard-stat-item">
                    <span>현재 보유 재고</span>
                    <strong><%=statSummary.get("total_stock")%> 켤레</strong>
                </div>

                <div class="dashboard-stat-item">
                    <span>안전 재고 미만</span>
                    <strong><%=statSummary.get("low_stock_count")%> 건</strong>
                </div>

            </div>

            <% if(dailyStats == null){ %>
                <div class="dashboard-empty">입출고 통계 조회에 실패했습니다.</div>
            <% }else if(dailyStats.isEmpty()){ %>
                <div class="dashboard-empty">최근 입출고 내역이 없습니다.</div>
            <% }else{ %>
                <div class="dashboard-stat-chart">
                	<canvas id="dashboardIoChart"></canvas>
                </div>
            <% } %>

        <% }else{ %>
            <div class="dashboard-empty">통계 정보를 조회할 수 없습니다.</div>
        <% } %>

    <% }else{ %>

    <div class="dashboard-panel-title">
        <h3>물류 통계 분석 (최근 30일)</h3>
        <a href="<%=contextPath%>/purchase/orderList.jsp">발주 목록 보기 ›</a>

    </div>

    <% if(supplierStats != null){ %>
        <div class="dashboard-stat-grid">
            <div class="dashboard-stat-item">
                <span>총 발주 수량</span>
                <strong><%=supplierStats.get("total_qty")%> 켤레</strong>
            </div>

            <div class="dashboard-stat-item">
                <span>배송 준비 수량</span>
                <strong><%=supplierStats.get("preparing_qty")%> 켤레</strong>
            </div>

            <div class="dashboard-stat-item">
                <span>발송 수량</span>
                <strong><%=supplierStats.get("shipped_qty")%> 켤레</strong>
            </div>

            <div class="dashboard-stat-item">
                <span>입고 완료 수량</span>
                <strong><%=supplierStats.get("received_qty")%> 켤레</strong>
            </div>

        </div>
        <div class="dashboard-stat-chart">
            <canvas id="supplierChart"></canvas>
        </div>

    <% }else{ %>

        <div class="dashboard-empty">
            공급업체 통계를 조회할 수 없습니다.
        </div>

    <% } %>

<% } %>

</div>
    <!-- 최근 활동 및 업무 내역 -->
    <div class="dashboard-panel">

        <% if(permission == 1){ %>

            <!-- 관리자 최근 활동 기록 -->
            <div class="dashboard-panel-title">

                <h3>최근 활동 기록</h3>

                <a href="<%=contextPath%>/user/logList.jsp">전체보기 ›</a>

            </div>

            <%
                if(recentLogs == null){
            %>

                <div class="dashboard-empty">
                    활동 기록 조회 중 오류가 발생했습니다.
                </div>

            <%
                }else if(recentLogs.isEmpty()){
            %>

                <div class="dashboard-empty">
                    최근 활동 기록이 없습니다.
                </div>

            <%
                }else{
                    for(ActivityLogBean bean : recentLogs){
            %>

                <div class="dashboard-log">

                    <span class="dashboard-log-time"><%=bean.getCreated_at() == null ? "-" :
                    	logSdf.format(bean.getCreated_at())%>
                    </span>

                    <span class="dashboard-log-dot"></span>

                    <span class="dashboard-log-user"><%=HtmlUtil.escape(bean.getUser_id())%>
                    </span>

                    <span class="dashboard-log-action">
                        <%=HtmlUtil.escape(ActivityLogUtil.getActionName(bean.getAction()))%>
                    </span>

                </div>

            <%
                    }
                }
            %>

        <% }else{ %>

            <!-- 창고 관리자 및 공급업체 최근 업무 내역 -->
            <div class="dashboard-panel-title">

                <h3>최근 업무 내역</h3>

                <a href="<%=contextPath%>/purchase/orderList.jsp">
                    전체보기 ›
                </a>

            </div>

            <%
                if(recentOrders == null){
            %>

                <div class="dashboard-empty">
                    업무 내역 조회 중 오류가 발생했습니다.
                </div>

            <%
                }else if(recentOrders.isEmpty()){
            %>

                <div class="dashboard-empty">
                    최근 업무 내역이 없습니다.
                </div>

            <%
                }else{
                    for(PurchaseOrderBean bean : recentOrders){
            %>

                <div class="dashboard-log">

                    <span class="dashboard-log-time">
                        <%=bean.getRequested_at() == null ? "-" :
                            logSdf.format(bean.getRequested_at())%>
                    </span>

                    <span class="dashboard-log-dot"></span>

                    <span class="dashboard-log-user">
                        발주번호 #<%=bean.getPo_id()%>
                    </span>

                    <span class="dashboard-log-action">
                        <%=HtmlUtil.escape(
                            OrderStatusUtil.getStatusName(bean.getOrder_status()))%>
                    </span>

                </div>

            <%
                    }
                }
            %>

        <% } %>

    </div>

</div>

<% if(statSummary != null && dailyStats != null && !dailyStats.isEmpty()){ %>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<script>

    new Chart(document.getElementById("dashboardIoChart"), {

        type: "bar",

        data: {

            labels: <%=chartLabels.toString()%>,

            datasets: [

                {
                    label: "입고 수량",
                    data: <%=chartInData.toString()%>,
                    backgroundColor: "rgba(25, 113, 194, 0.7)"
                },

                {
                    label: "출고 수량",
                    data: <%=chartOutData.toString()%>,
                    backgroundColor: "rgba(232, 89, 12, 0.7)"
                }

            ]
        },

        options: {

            responsive: true,
            maintainAspectRatio: false,

            scales: {
                y: {
                    beginAtZero: true
                }
            }
        }

    });

</script>

<% } %>
<!-- 공급업체 전용 그래프 -->
<% if(permission == 2 && supplierStats != null){ %>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<script>

    new Chart(document.getElementById("supplierChart"), {

        type: "bar",

        data: {

            labels: ["총 발주", "배송 준비", "발송", "입고 완료"],

            datasets: [{

                label: "수량 (켤레)",

                data: [
                    <%=supplierStats.get("total_qty")%>,
                    <%=supplierStats.get("preparing_qty")%>,
                    <%=supplierStats.get("shipped_qty")%>,
                    <%=supplierStats.get("received_qty")%>
                ],

                backgroundColor: [
                    "rgba(49, 93, 156, 0.7)",
                    "rgba(183, 121, 50, 0.7)",
                    "rgba(232, 89, 12, 0.7)",
                    "rgba(49, 131, 90, 0.7)"
                ],

                maxBarThickness: 100

            }]
        },

        options: {

            responsive: true,
            maintainAspectRatio: false,

            plugins: {
                legend: {
                    display: false
                }
            },

            scales: {
                y: {
                    beginAtZero: true,
                    ticks: {
                        precision: 0
                    }
                }
            }
        }
    });

</script>

<% } %>
<%@ include file="/common/bottom.jsp" %>
