<%@page import="shipment.bean.NotificationBean"%>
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
    ArrayList<NotificationBean> lists = ndao.getNotificationList(loginUserId);

    // 읽지 않은 알림 필터링
    String filterRead = request.getParameter("is_read");

    if(lists == null){
        lists = new ArrayList<NotificationBean>();
    }

    if("N".equals(filterRead)){

        ArrayList<NotificationBean> unreadLists = new ArrayList<>();

        for(NotificationBean nb : lists){

            if("N".equals(nb.getIs_read())){
                unreadLists.add(nb);
            }
        }

        lists = unreadLists;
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

조회된 알림 <%=lists.size()%>개

<table border="1" width="900" align="center">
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
		<td colspan="7" align="center">등록된 알림이 없습니다.</td>
	</tr>
	<% }else{
		for(NotificationBean nb : lists){	%>
	<tr>
		<td><%=nb.getNotification_id() %></td>
		<td><a href="issueDetail.jsp?issue_id=<%=nb.getIssue_id()%>"><%=nb.getIssue_id()%></a></td>
		<td><%=HtmlUtil.escape(nb.getMessage()) %></td>
		<td><%="Y".equals(nb.getIs_read()) ? "읽음":"미확인" %></td>
		<td><%=nb.getCreated_at() %></td>
		<td><%=nb.getRead_at()==null ? "-":nb.getRead_at() %></td>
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
<%@ include file="/common/bottom.jsp" %>