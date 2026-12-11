<%@page import="masterdata.dao.SupplierDAO"%>
<%@page import="common.AuthCheck"%>
<%@page import="java.sql.Timestamp"%>
<%@page import="java.time.LocalDate"%>
<%@page import="java.time.format.DateTimeParseException"%>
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

    if (msg == null) {
%>
<jsp:useBean id="sb" class="masterdata.bean.SupplierBean"></jsp:useBean>
<jsp:setProperty property="supply_name" name="sb"/>
<jsp:setProperty property="address" name="sb"/>
<jsp:setProperty property="phone" name="sb"/>
<jsp:setProperty property="email" name="sb"/>
<%
        sb.setSupply_id(supply_id);
        url = "supplierUpdate.jsp?supply_id=" + supply_id;
        String start = request.getParameter("contract_start_at");
        String end = request.getParameter("contract_end_at");

        // 저장 전에 필수 항목과 계약 기간 확인
        if (sb.getSupply_name() == null || sb.getSupply_name().isBlank()
                || sb.getAddress() == null || sb.getAddress().isBlank()
                || sb.getPhone() == null || sb.getPhone().isBlank()
                || start == null || start.isBlank()) {
            msg = "공급업체명, 주소, 전화번호, 계약 시작일을 입력해 주세요.";
        } else {
            try {
                LocalDate startDate = LocalDate.parse(start);
                LocalDate endDate = end == null || end.isBlank() ? null : LocalDate.parse(end);
                if (endDate != null && endDate.isBefore(startDate)) {
                    msg = "계약 종료일은 시작일보다 빠를 수 없습니다.";
                } else {
                    sb.setContract_start_at(Timestamp.valueOf(startDate.atStartOfDay()));
                    sb.setContract_end_at(endDate == null ? null : Timestamp.valueOf(endDate.atStartOfDay()));
                }
            } catch (DateTimeParseException e) {
                msg = "계약 날짜 형식을 확인해 주세요.";
            }
        }

        // 입력값을 모두 확인한 뒤에만 저장
        if (msg == null) {
            SupplierDAO dao = SupplierDAO.getInstance();
            int cnt = dao.updateSupplier(sb, loginUserId);
            if (cnt > 0) {
                msg = "공급업체 정보 수정 성공";
                url = "supplierDetail.jsp?supply_id=" + supply_id;
            } else {
                msg = "공급업체 정보 수정 실패";
            }
        }
    }
%>

<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
