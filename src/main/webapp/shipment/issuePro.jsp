<%@page import="common.AuthCheck"%>
<%@page import="java.nio.charset.StandardCharsets"%>
<%@page import="java.sql.SQLException"%>
<%@page import="java.util.Arrays"%>
<%@page import="shipment.bean.OrderIssueBean"%>
<%@page import="shipment.dao.OrderIssueDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!-- 업무 문제 등록(check=1, 공급업체·창고) / 처리 시작(check=2, 관리자) / 해결(check=3, 관리자) -->
<%!
	long toLong(String s) {
		try {
			return Long.parseLong(s.trim());
		} catch (Exception e) {
			return 0;
		}
	}

	// DB 컬럼은 바이트 단위라 바이트로 검사 (한글 3바이트)
	boolean tooLong(String s, int maxBytes) {
		return s != null && s.getBytes(StandardCharsets.UTF_8).length > maxBytes;
	}

	boolean blank(String s) {
		return s == null || s.trim().isEmpty();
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
        msg = "권한이 없습니다.";
        url = "../common/dashboard.jsp";
    }

    String check = request.getParameter("check");
    OrderIssueDAO dao = OrderIssueDAO.getInstance();

    if (msg == null) {
        try {
            if ("1".equals(check)) { // 등록
                url = "issueForm.jsp";

                String type = request.getParameter("issue_type");
                String title = request.getParameter("title");
                String description = request.getParameter("description");
                long poId = toLong(request.getParameter("po_id"));

                if (permission != 2 && permission != 3) {
                    msg = "업무 문제 등록 권한이 없습니다.";
                    url = "issueList.jsp";
                } else if (poId <= 0) {
                    msg = "발주를 선택해 주세요.";
                } else if (!Arrays.asList("ORDER_PROBLEM", "DELIVERY_PROBLEM",
                        "DELIVERY_DELAY", "RECEIPT_MISMATCH").contains(type)) {
                    msg = "유형을 선택해 주세요.";
                } else if (blank(title) || blank(description)) {
                    msg = "제목과 내용을 입력해 주세요.";
                } else if (tooLong(title, 300) || tooLong(description, 3000)) {
                    msg = "제목 또는 내용이 너무 깁니다.";
                } else {
                    OrderIssueBean bean = new OrderIssueBean();
                    bean.setPo_id(poId);
                    bean.setIssue_type(type);
                    bean.setTitle(title.trim());
                    bean.setDescription(description.trim());

                    long newId = dao.insertIssueTrans(bean, userId);
                    url = "issueDetail.jsp?issue_id=" + newId;
                }

            } else if ("2".equals(check)) { // 처리 시작
                long issueId = toLong(request.getParameter("issue_id"));
                url = "issueDetail.jsp?issue_id=" + issueId;

                if (permission != 1) {
                    msg = "관리자만 처리할 수 있습니다.";
                } else {
                    dao.startIssueTrans(issueId, userId);
                }

            } else if ("3".equals(check)) { // 해결
                long issueId = toLong(request.getParameter("issue_id"));
                String resolution = request.getParameter("resolution");
                url = "issueDetail.jsp?issue_id=" + issueId;

                if (permission != 1) {
                    msg = "관리자만 해결 처리할 수 있습니다.";
                } else if (blank(resolution)) {
                    msg = "해결 내용을 입력해 주세요.";
                } else if (tooLong(resolution, 3000)) {
                    msg = "해결 내용이 너무 깁니다.";
                } else {
                    dao.resolveIssueTrans(issueId, resolution.trim(), userId);
                }

            } else {
                msg = "잘못된 요청입니다.";
            }

        } catch (SQLException e) {
            e.printStackTrace();
            msg = "처리하지 못했습니다. 권한이나 현재 상태를 확인해 주세요.";
        }
    }

    if (msg == null) {
        response.sendRedirect(url);
        return;
    }
%>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>