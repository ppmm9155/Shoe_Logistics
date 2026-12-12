<%@page import="common.AuthCheck"%>
<%@page import="common.HtmlUtil"%>
<%@page import="common.IssueStatusUtil"%>
<%@page import="java.sql.Timestamp"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="shipment.bean.OrderIssueBean"%>
<%@page import="shipment.dao.OrderIssueDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!-- 업무 문제 상세 조회 및 해결 내용 입력: 조회 전체(권한별 범위) / 처리·해결은 관리자 -->
<%!
	String nv(String s) {
		return s == null ? "-" : HtmlUtil.escape(s);
	}

	// 여러 줄 텍스트: escape 후 줄바꿈 유지
	String lines(String s) {
		return s == null ? "-" : HtmlUtil.escape(s).replace("\n", "<br>");
	}

	String dt(Timestamp t) {
		return t == null ? "-" : new SimpleDateFormat("yyyy-MM-dd HH:mm").format(t);
	}
%>
<%
    request.setCharacterEncoding("UTF-8");

    String msg = null;
    String url = "issueList.jsp";
    String userId = (String) session.getAttribute("user_id");
    int permission = 0;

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
        url = "../common/dashboard.jsp";
    }

    long issueId = 0;
    if (msg == null) {
        try {
            issueId = Long.parseLong(request.getParameter("issue_id").trim());
        } catch (Exception e) {
            msg = "업무 문제 번호를 확인해 주세요.";
        }
    }

    OrderIssueBean d = null;
    if (msg == null) {
        d = OrderIssueDAO.getInstance().selectIssueDetail(issueId, userId);
        if (d == null) {
            msg = "업무 문제를 찾을 수 없거나 조회 권한이 없습니다.";
        } else {
            // 들어오면 내 알림 읽음 처리 (top.jsp 개수보다 먼저)
            OrderIssueDAO.getInstance().markRead(issueId, userId);
        }
    }

    request.setAttribute("pageTitle", "업무 문제 상세");

    if (msg == null) {
        String st = d.getIssue_status();
%>

<%@ include file="/common/top.jsp"%>

<h3>업무 문제</h3>
<table border="1">
	<tr>
		<th>번호</th>
		<td><%=d.getIssue_id()%></td>
		<th>상태</th>
		<td><%=IssueStatusUtil.statusName(st)%></td>
	</tr>
	<tr>
		<th>유형</th>
		<td><%=IssueStatusUtil.typeName(d.getIssue_type())%></td>
		<th>신고자 / 신고일</th>
		<td><%=nv(d.getReported_by())%> / <%=dt(d.getDetected_at())%></td>
	</tr>
	<tr>
		<th>제목</th>
		<td colspan="3"><%=nv(d.getTitle())%></td>
	</tr>
	<tr>
		<th>내용</th>
		<td colspan="3"><%=lines(d.getDescription())%></td>
	</tr>
</table>

<h3>관련 발주</h3>
<table border="1">
	<tr>
		<th>발주 번호</th>
		<td><%=d.getPo_id()%></td>
		<th>발주 상태</th>
		<td><%=nv(d.getOrder_status())%></td>
	</tr>
	<tr>
		<th>상품</th>
		<td><%=nv(d.getProduct_name())%></td>
		<th>수량</th>
		<td><%=d.getOrder_quantity()%></td>
	</tr>
	<tr>
		<th>공급업체</th>
		<td><%=nv(d.getSupply_name())%></td>
		<th>창고</th>
		<td><%=nv(d.getStorage_name())%></td>
	</tr>
	<tr>
		<th>납품 예정일</th>
		<td colspan="3"><%=dt(d.getExpected_at())%></td>
	</tr>
</table>

<% if ("RESOLVED".equals(st)) { %>

<h3>해결 내용</h3>
<table border="1">
	<tr>
		<th>처리자 / 처리일</th>
		<td><%=nv(d.getResolved_by())%> / <%=dt(d.getResolved_at())%></td>
	</tr>
	<tr>
		<th>내용</th>
		<td><%=lines(d.getResolution())%></td>
	</tr>
</table>

<% } else if (permission == 1) { %>

<h3>처리</h3>

<% if ("OPEN".equals(st)) { %>
<form method="post" action="issuePro.jsp">
	<input type="hidden" name="check" value="2">
	<input type="hidden" name="issue_id" value="<%=d.getIssue_id()%>">
	<input type="submit" value="처리 시작">
</form>
<% } %>

<form method="post" action="issuePro.jsp" onsubmit="return checkResolve(this)">
	<input type="hidden" name="check" value="3">
	<input type="hidden" name="issue_id" value="<%=d.getIssue_id()%>">
	<textarea name="resolution" rows="5" cols="70" placeholder="해결 내용을 입력하세요"></textarea><br>
	<input type="submit" value="해결 완료">
</form>

<script src="<%=request.getContextPath()%>/assets/js/validation.js"></script>
<script type="text/javascript">
	function checkResolve(f) {
		if (!checkRequired(f.resolution, '해결 내용')) return false;
		if (!checkMaxLength(f.resolution, '해결 내용', 1000)) return false;
		return confirm('해결 처리하면 신고자에게 알림이 갑니다. 진행할까요?');
	}
</script>

<% } %>

<br>
<input type="button" value="목록으로" onclick="location.href='issueList.jsp'">

<%@ include file="/common/bottom.jsp"%>

<% } else { %>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>
<% } %>