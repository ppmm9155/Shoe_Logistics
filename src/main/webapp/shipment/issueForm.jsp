<%@page import="common.AuthCheck"%>
<%@page import="java.util.ArrayList"%>
<%@page import="purchase.bean.PurchaseOrderBean"%>
<%@page import="shipment.dao.OrderIssueDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!-- 업무 문제 등록: 공급업체·창고 관리자(관련 업무) / 관리자 직접 등록은 협의 중 -->
<%
    request.setCharacterEncoding("UTF-8");

    String msg = null;
    String url = "issueList.jsp";
    String userId = (String) session.getAttribute("user_id");
    int permission = 0;

    if (userId == null || userId.isBlank()) {
        msg = "로그인이 필요합니다.";
        url = "../user/login.jsp";
    } else if (AuthCheck.hasPermission(userId, 2)) {
        permission = 2;
    } else if (AuthCheck.hasPermission(userId, 3)) {
        permission = 3;
    } else {
        msg = "업무 문제 등록 권한이 없습니다.";
    }

    ArrayList<PurchaseOrderBean> orders = new ArrayList<PurchaseOrderBean>();
    if (msg == null) {
        orders = OrderIssueDAO.getInstance().selectReportableOrders(userId);
    }

    // 납품 지연 목록에서 넘어온 경우 미리 선택
    String prePo = request.getParameter("po_id");
    String preType = request.getParameter("type");
    if (prePo == null) prePo = "";
    if (preType == null) preType = "";

    String[] typeCodes = permission == 3
            ? new String[]{"ORDER_PROBLEM", "DELIVERY_PROBLEM", "DELIVERY_DELAY", "RECEIPT_MISMATCH"}
            : new String[]{"ORDER_PROBLEM", "DELIVERY_PROBLEM", "DELIVERY_DELAY"};
    String[] typeNames = permission == 3
            ? new String[]{"발주 문제", "배송 문제", "납품 지연", "입고 불일치"}
            : new String[]{"발주 문제", "배송 문제", "납품 지연"};

    request.setAttribute("pageTitle", "업무 문제 등록");

    if (msg == null) {
%>

<%@ include file="/common/top.jsp"%>

<h3>업무 문제 등록</h3>

<form name="issueForm" method="post" action="issuePro.jsp" onsubmit="return checkIssue(this)">
	<input type="hidden" name="check" value="1">
	<table>
		<tr>
			<td>발주 번호 <span class="required-mark" aria-hidden="true">*</span></td>
			<td>
				<select name="po_id">
					<option value="">-- 발주 선택 --</option>
					<% for (PurchaseOrderBean pb : orders) {
						String poStr = String.valueOf(pb.getPo_id()); %>
					<option value="<%=poStr%>" <%=poStr.equals(prePo) ? "selected" : ""%>>
						발주 #<%=poStr%> (<%=pb.getOrder_status()%>)
					</option>
					<% } %>
				</select>
				<% if (orders.isEmpty()) { %>
					<span>신고할 수 있는 발주가 없습니다.</span>
				<% } %>
			</td>
		</tr>
		<tr>
			<td>유형 <span class="required-mark" aria-hidden="true">*</span></td>
			<td>
				<select name="issue_type">
					<option value="">-- 유형 선택 --</option>
					<% for (int i = 0; i < typeCodes.length; i++) { %>
					<option value="<%=typeCodes[i]%>" <%=typeCodes[i].equals(preType) ? "selected" : ""%>>
						<%=typeNames[i]%>
					</option>
					<% } %>
				</select>
			</td>
		</tr>
		<tr>
			<td>제목 <span class="required-mark" aria-hidden="true">*</span></td>
			<td><input type="text" name="title" size="60" maxlength="100" required></td>
		</tr>
		<tr>
			<td>내용 <span class="required-mark" aria-hidden="true">*</span></td>
			<td><textarea name="description" rows="8" cols="70" maxlength="1000" required></textarea></td>
		</tr>
		<tr>
			<td colspan="2" align="center">
				<input type="submit" class="btn" value="등록">
				<input type="button" class="btn line" value="목록으로" onclick="location.href='issueList.jsp'">
			</td>
		</tr>
	</table>
</form>

<script src="<%=request.getContextPath()%>/assets/js/validation.js"></script>
<script type="text/javascript">
	function checkIssue(f) {
		if (!optionCheck(f.po_id, '발주 번호')) return false;
		if (!optionCheck(f.issue_type, '유형')) return false;

		if (!checkRequired(f.title, '제목')) return false;
		if (!checkMaxLength(f.title, '제목', 100)) return false;

		if (!checkRequired(f.description, '내용')) return false;
		if (!checkMaxLength(f.description, '내용', 1000)) return false;

		return true;
	}
</script>

<%@ include file="/common/bottom.jsp"%>

<% } else { %>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>
<% } %>