<%@page import="masterdata.dao.SupplierDAO"%>
<%@page import="common.AuthCheck"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    String msg = null;
    String url = null;

    // 로그인과 관리자 권한을 확인하고 안내할 화면을 정함
    String loginUserId = (String) session.getAttribute("user_id");
    if (loginUserId == null || loginUserId.isBlank()) {
        msg = "로그인이 필요합니다.";
        url = "../user/login.jsp";
    } else if (!AuthCheck.hasPermission(loginUserId, 1)) {
        msg = "관리자만 이용할 수 있습니다.";
        url = "../common/dashboard.jsp";
    } else if (!"POST".equals(request.getMethod())) {
        // 변경 요청은 화면의 POST 폼으로만 받음
        msg = "화면에서 다시 시도해 주세요.";
        url = "supplierList.jsp";
    } else {
        request.setCharacterEncoding("UTF-8");
    }

    // 관리자 검사를 통과한 요청의 업체 번호만 확인
    long supply_id = 0;
    if (msg == null) {
        try {
            supply_id = Long.parseLong(request.getParameter("supply_id"));
        } catch (NumberFormatException e) {
            supply_id = 0;
        }

        if (supply_id <= 0 || supply_id > 9_999_999_999L) {
            msg = "공급업체 번호를 확인해 주세요.";
            url = "supplierList.jsp";
        }
    }

    // 검사에 통과한 요청만 계약 상태 변경
    // 검사에 통과한 요청만 계약 상태 변경
if (msg == null) {
    SupplierDAO dao = SupplierDAO.getInstance();

    int cnt = dao.terminateSupplier(supply_id, loginUserId);

    if (cnt == 1) {
        msg = "공급업체 계약 종료 성공";
    } else if (cnt == -2) {
        msg = "미완료된 발주가 있어 계약을 종료할 수 없습니다. 발주 내역을 먼저 처리해 주세요.";
    } else if (cnt == 0) {
        msg = "이미 종료되었거나 종료할 수 없는 공급업체입니다.";
    } else {
        msg = "공급업체 계약 종료 중 오류가 발생했습니다.";
    }

    url = "supplierDetail.jsp?supply_id=" + supply_id;
}
%>

<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
