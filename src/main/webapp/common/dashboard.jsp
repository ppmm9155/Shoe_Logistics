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
    SimpleDateFormat logSdf =
        new SimpleDateFormat("MM-dd HH:mm");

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

            <div class="flow-item">
                <span>발주</span>
                <strong>
                    <%=orderCount == -1 ? "-" : orderCount%>
                </strong>
                <small>건</small>
            </div>

            <span class="flow-arrow">→</span>

            <div class="flow-item">
                <span>승인</span>
                <strong>
                    <%=approveCount == -1 ? "-" : approveCount%>
                </strong>
                <small>건</small>
            </div>

            <span class="flow-arrow">→</span>

            <div class="flow-item">
                <span>배송</span>
                <strong>
                    <%=shipmentCount == -1 ? "-" : shipmentCount%>
                </strong>
                <small>건</small>
            </div>

            <span class="flow-arrow">→</span>

            <div class="flow-item">
                <span>입고</span>
                <strong>
                    <%=stockInCount == -1 ? "-" : stockInCount%>
                </strong>
                <small>건</small>
            </div>

            <% if(permission != 2){ %>

                <span class="flow-arrow">→</span>

                <div class="flow-item">
                    <span>출고</span>
                    <strong>
                        <%=stockOutCount == -1 ? "-" : stockOutCount%>
                    </strong>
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

        <a href="<%=contextPath%>/shipment/shipmentList.jsp"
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

        <a href="<%=contextPath%>/shipment/issueList.jsp"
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

    <!-- 추후 Chart.js 적용 -->
    <div class="dashboard-panel">

        <h3>물류 통계 분석</h3>

        <div class="dashboard-chart">
            물류 통계 그래프 준비 중
        </div>

    </div>

    <!-- 최근 활동 및 업무 내역 -->
    <div class="dashboard-panel">

        <% if(permission == 1){ %>

            <!-- 관리자 최근 활동 기록 -->
            <div class="dashboard-panel-title">

                <h3>최근 활동 기록</h3>

                <a href="<%=contextPath%>/user/logList.jsp">
                    전체보기 ›
                </a>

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

                    <span class="dashboard-log-time">
                        <%=bean.getCreated_at() == null ? "-" :
                            logSdf.format(bean.getCreated_at())%>
                    </span>

                    <span class="dashboard-log-dot"></span>

                    <span class="dashboard-log-user">
                        <%=HtmlUtil.escape(bean.getUser_id())%>
                    </span>

                    <span class="dashboard-log-action">
                        <%=HtmlUtil.escape(
                            ActivityLogUtil.getActionName(bean.getAction()))%>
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

<%@ include file="/common/bottom.jsp" %>