<%@page import="shipment.dao.NotificationDAO"%>
<%@page import="user.bean.UserBean"%>
<%@page import="user.dao.UserDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
	request.setCharacterEncoding("UTF-8");

	//POST 요청 확인
	if (!"POST".equalsIgnoreCase(request.getMethod())) {
		response.sendError(405);
		return;
	}

	// 로그인 확인
	String loginUserId = (String) session.getAttribute("user_id");

	if (loginUserId == null || loginUserId.isBlank()) {
		response.sendRedirect(request.getContextPath() + "/user/login.jsp");
		return;
	}

	// 활성 계정 확인
	UserDAO udao = UserDAO.getInstance();
	UserBean ub = udao.getUser(loginUserId);

	if (ub == null || !"Y".equals(ub.getStatus())) {
		response.sendError(403);
		return;
	}
	
	// 알림 번호 받기
	long notification_id = 0;
    try{
        notification_id = Long.parseLong(request.getParameter("notification_id"));
    }catch(NumberFormatException e){
        response.sendError(400);
        return;
    }

	// 알림 번호 유효성 검사
	 if(notification_id <= 0){
        response.sendError(400);
        return;
    }
	
	// 본인 알림 읽음 처리
	NotificationDAO ndao = NotificationDAO.getInstance();

    int cnt = ndao.readNotification(notification_id, loginUserId); 

    String msg = "";

    if(cnt == 1){
        msg = "읽음 처리되었습니다.";
    }else if(cnt == 0){
        msg = "이미 읽은 알림이거나 접근할 수 없는 알림입니다.";
    }else{
        msg = "읽음 처리에 실패했습니다.";
    }
%>   
 
<script type="text/javascript">
	alert("<%=msg%>");
	location.href="notificationList.jsp";
</script>