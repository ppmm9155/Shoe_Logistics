<%@page import="common.DateUtil"%>
<%@page import="common.OrderStatusUtil"%>
<%@page import="common.AuthCheck"%>
<%@page import="common.Paging"%>
<%@page import="common.HtmlUtil"%>
<%@page import="common.IssueStatusUtil"%>
<%@page import="java.sql.Timestamp"%>
<%@page import="java.util.ArrayList"%>
<%@page import="shipment.bean.OrderIssueBean"%>
<%@page import="shipment.dao.OrderIssueDAO"%>
<%@page import="purchase.bean.PurchaseOrderBean"%>
<%@page import="purchase.dao.PurchaseOrderDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!-- 업무 문제 목록(알림 통합) 및 납품 지연 조회: 전체 (권한별 범위 제한) -->
<%!
	String nv(String s) {
		return s == null ? "-" : HtmlUtil.escape(s);
	}

	String dt(Timestamp t) {
		return DateUtil.dateTime(t);
	}

	String day(Timestamp t) {
		return DateUtil.date(t);
	}
%>
<%
    request.setCharacterEncoding("UTF-8");

    String msg = null;
    String url = "../common/dashboard.jsp";
    String userId = (String) session.getAttribute("user_id");
    int permission = 0;
    boolean unresolvedOnly = "UNRESOLVED".equals(request.getParameter("status"));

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
        msg = "업무 문제 조회 권한이 없습니다.";
    }

    ArrayList<OrderIssueBean> lists = new ArrayList<OrderIssueBean>();
    ArrayList<PurchaseOrderBean> delayed = new ArrayList<PurchaseOrderBean>();

    int issueCount = 0;
    int delayedCount = 0;
    Paging issuePaging = null;
    Paging delayedPaging = null;
    boolean issueQueryError = false;
    boolean delayedQueryError = false;

    if (msg == null) {
        OrderIssueDAO issueDao = OrderIssueDAO.getInstance();

        if (!unresolvedOnly) {
            // 전체 목록에서 납품 지연을 감지하고 등록
            try {
                issueDao.detectDelayedIssues(userId);
            } catch(java.sql.SQLException e) {
                application.log("납품 지연 자동 등록 실패", e);
            }
        }
        issueCount = issueDao.getIssueCount(userId, unresolvedOnly);
        issuePaging = new Paging(request.getParameter("pageNum"), issueCount);
        lists = issueCount < 0 ? null : issueDao.selectIssueList(userId, unresolvedOnly,
            issuePaging.getStartRow(), issuePaging.getEndRow());
        issueQueryError = lists == null;
        if(issueQueryError){
            lists = new ArrayList<OrderIssueBean>();
            issuePaging = null;
        }

        if(!unresolvedOnly){
            PurchaseOrderDAO orderDao = PurchaseOrderDAO.getInstance();
            delayedCount = orderDao.getOrderCount(userId, null, null, null, null,
                null, null, null, true);
            delayedPaging = new Paging(request.getParameter("delayedPageNum"), delayedCount, "delayedPageNum");
            delayed = delayedCount < 0 ? null : orderDao.getOrderList(userId, null, null, null, null,
                null, null, null, true, true, delayedPaging.getStartRow(), delayedPaging.getEndRow());
            delayedQueryError = delayed == null;
            if(delayedQueryError){
                delayed = new ArrayList<PurchaseOrderBean>();
                delayedPaging = null;
            }
        }
    }

    String issueTitle = unresolvedOnly ? "미해결 업무 문제" : "업무 문제";
    request.setAttribute("pageTitle", issueTitle);

    if (msg == null) {
%>

<%@ include file="/common/top.jsp"%>

<h2><%=issueTitle%></h2>
<div class="toolbar">
    <a href="issueList.jsp" class="<%=!unresolvedOnly ? "btn" : "btn line"%>">전체 업무 문제</a>
    <a href="issueList.jsp?status=UNRESOLVED" class="<%=unresolvedOnly ? "btn" : "btn line"%>">미해결 업무 문제</a>
    <a href="notificationList.jsp" class="btn line">내 알림 목록</a>
    <% if (permission == 2 || permission == 3) { %>
        <a href="issueForm.jsp" class="btn toolbar-register">+ 업무 문제 등록</a>
    <% } %>
</div>
<p class="list-count">조회 결과 <strong><%=issueQueryError ? 0 : issueCount%></strong>건</p>
<div class="list-table-wrap">
<table class="list-table">
	<tr>
		<th>번호</th>
		<th>발주 번호</th>
		<th>유형</th>
		<th>제목</th>
		<th>상태</th>
		<th>신고자</th>
		<th>신고일</th>
	</tr>

	<% if (lists.isEmpty()) { %>
	<tr>
		<td colspan="7" align="center"><%=issueQueryError ? "업무 문제 조회 중 오류가 발생했습니다." : "등록된 업무 문제가 없습니다."%></td>
	</tr>
	<% } %>

	<% for (OrderIssueBean ib : lists) { %>
	<tr class="<%="N".equals(ib.getIs_read()) ? "unread-row" : ""%>">
		<td><%=ib.getIssue_id()%></td>
		<td><%=ib.getPo_id()%></td>
		<td><%=IssueStatusUtil.typeName(ib.getIssue_type())%></td>
		<td align="left">
			<% if ("N".equals(ib.getIs_read())) { %>
				<strong style="color: #d33;">● 새 알림</strong>
			<% } %>
			<a href="issueDetail.jsp?issue_id=<%=ib.getIssue_id()%>"><%=nv(ib.getTitle())%></a>
		</td>
		<td><span class="badge <%=IssueStatusUtil.statusClass(ib.getIssue_status())%>"><%=HtmlUtil.escape(IssueStatusUtil.statusName(ib.getIssue_status()))%></span></td>
		<td><%=nv(ib.getReported_by())%></td>
		<td><%=dt(ib.getDetected_at())%></td>
	</tr>
	<% } %>
</table>
</div>
<% request.setAttribute("paging", issuePaging); %>
<jsp:include page="/common/paging.jsp" />



<% if (!unresolvedOnly) { %>
<h3>납품 지연 발주</h3>
<p class="list-count">조회 결과 <strong><%=delayedQueryError ? 0 : delayedCount%></strong>건</p>
<div class="list-table-wrap">
<table class="list-table">
	<tr>
		<th>발주 번호</th>
		<th>발주 상태</th>
		<th>납품 예정일</th>
		<% if (permission == 2 || permission == 3) { %>
		<th>신고</th>
		<% } %>
	</tr>

	<% if (delayed.isEmpty()) { %>
	<tr>
		<td colspan="<%=permission == 1 ? 3 : 4%>" align="center"><%=delayedQueryError ? "납품 지연 발주 조회 중 오류가 발생했습니다." : "납품 지연 발주가 없습니다."%></td>
	</tr>
	<% } %>

	<% for (PurchaseOrderBean pb : delayed) { %>
	<tr align="center">
		<td><%=pb.getPo_id()%></td>
		<td><span class="badge <%=OrderStatusUtil.getStatusClass(pb.getOrder_status())%>"><%=HtmlUtil.escape(OrderStatusUtil.getStatusName(pb.getOrder_status()))%></span></td>
		<td><%=day(pb.getExpected_at())%></td>
		<% if (permission == 2 || permission == 3) { %>
		<td>
			<input type="button" class="btn" value="지연 신고"
				onclick="location.href='issueForm.jsp?po_id=<%=pb.getPo_id()%>&type=DELIVERY_DELAY'">
		</td>
		<% } %>
	</tr>
	<% } %>
</table>
</div>
<% request.setAttribute("paging", delayedPaging); %>
<jsp:include page="/common/paging.jsp" />
<% } %>

<%@ include file="/common/bottom.jsp"%>

<% } else { %>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>
<% } %>
