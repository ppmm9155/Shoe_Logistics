<%@page import="common.DateUtil"%>
<%@page import="shipment.bean.NotificationBean"%>
<%@page import="common.Paging"%>
<%@page import="java.util.ArrayList"%>
<%@page import="shipment.dao.NotificationDAO"%>
<%@page import="user.bean.UserBean"%>
<%@page import="user.dao.UserDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

    
<%
    //로그인 확인
    String loginUserId = (String) session.getAttribute("user_id");

    if (loginUserId == null || loginUserId.isBlank()) {
    	response.sendRedirect(request.getContextPath() + "/user/login.jsp");
    	return;
    }

    
 	// 활성 계정 확인
    UserDAO udao = UserDAO.getInstance();
    UserBean ub = udao.getUser(loginUserId);

    if(ub == null || !"Y".equals(ub.getStatus())){
        response.sendError(403);
        return;
    }


 	// 본인 알림 목록 조회
    NotificationDAO ndao = NotificationDAO.getInstance();
    // 읽지 않은 알림 조건을 포함하여 전체 건수와 페이지 조회
    String filterRead = request.getParameter("is_read");
    boolean unreadOnly = "N".equals(filterRead);
    int notificationCount = ndao.getNotificationCount(loginUserId, unreadOnly);
    Paging notificationPaging = new Paging(request.getParameter("pageNum"), notificationCount);
    ArrayList<NotificationBean> lists = notificationCount < 0 ? null :
        ndao.getNotificationList(loginUserId, unreadOnly,
            notificationPaging.getStartRow(), notificationPaging.getEndRow());
    boolean notificationQueryError = lists == null;
    if(notificationQueryError){
        lists = new ArrayList<NotificationBean>();
    }else{
        request.setAttribute("paging", notificationPaging);
    }

    request.setAttribute("pageTitle", "알림 목록");
%>    
<%@ include file="/common/top.jsp" %>

<h2>알림 목록</h2>

<p>본인에게 등록된 알림을 확인할 수 있습니다.</p><br>

<div class="toolbar">
    <a href="issueList.jsp" class="btn line">업무 문제 목록</a>

    <a href="notificationList.jsp" class="<%=!"N".equals(filterRead) ? "btn" : "btn line"%>">
        전체 알림
    </a>

    <a href="notificationList.jsp?is_read=N" class="<%="N".equals(filterRead) ? "btn" : "btn line"%>">
        읽지 않은 알림
    </a>

</div>

<p class="list-count">조회 결과 <strong><%=notificationQueryError ? 0 : notificationCount%></strong>건</p>

<div class="list-table-wrap">
<table class="list-table">
	<tr>
		<th>알림 번호</th>
		<th>문제 번호</th>
		<th>알림 내용</th>
		<th>읽음 여부</th>
		<th>생성일</th>
		<th>확인일</th>
		<th>관리</th>
	</tr>
	<% if(lists.size()==0){ %>
	<tr>
		<td colspan="7" align="center"><%=notificationQueryError ? "알림 조회 중 오류가 발생했습니다." : "등록된 알림이 없습니다."%></td>
	</tr>
	<% }else{
		for(NotificationBean nb : lists){	%>
	<tr class="<%="N".equals(nb.getIs_read()) ? "unread-row" : ""%>">
		<td><%=nb.getNotification_id() %></td>
		<td><a href="issueDetail.jsp?issue_id=<%=nb.getIssue_id()%>"><%=nb.getIssue_id()%></a></td>
		<td class="notification-message"><%=HtmlUtil.escape(nb.getMessage()) %></td>
		<td><span class="badge <%="Y".equals(nb.getIs_read()) ? "cancelled" : "wait"%>"><%="Y".equals(nb.getIs_read()) ? "읽음" : "미확인"%></span></td>
		<td><%=DateUtil.dateTime(nb.getCreated_at())%></td>
		<td><%=DateUtil.dateTime(nb.getRead_at())%></td>
		<td align="center">
			<% if("N".equals(nb.getIs_read())){ %>
			<form action="notificationReadPro.jsp" method="post">
				<input type="hidden" name="notification_id" value="<%=nb.getNotification_id()%>">
				<button type="submit" class="btn">읽음 처리</button>
			</form>
			<% }else{ %>
			확인 완료
			<% } %>
		</td>
	</tr>
	<%	}
	}	%>
	
</table>
</div>
<jsp:include page="/common/paging.jsp" />
<%@ include file="/common/bottom.jsp" %>