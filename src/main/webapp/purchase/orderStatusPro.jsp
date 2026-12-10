<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="common.DBConnection" %>
<%@ page import="purchase.dao.PurchaseOrderDAO" %>

<%
    request.setCharacterEncoding("UTF-8");

    // 1. POST 방식 및 로그인 검사
    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendRedirect("orderList.jsp");
        return;
    }

    String userId = (String) session.getAttribute("user_id");
    Integer permission = (Integer) session.getAttribute("permission");

    // 수정: supply_id 세션 조회 제거

    if (userId == null || userId.trim().isEmpty() || permission == null) {
        out.println("<script>alert('로그인이 필요합니다.'); location.href='../user/login.jsp';</script>");
        return;
    }

    String action = request.getParameter("action");
    String poIdStr = request.getParameter("po_id");
    String reason = request.getParameter("decision_reason");
    String expectedStr = request.getParameter("expected_at");

    // 필수 요청 정보 검사
    if (action == null || action.trim().isEmpty()
            || poIdStr == null || poIdStr.trim().isEmpty()) {

        out.println("<script>alert('필수 요청 정보가 누락되었습니다.'); history.back();</script>");
        return;
    }

    long poId = 0;

    try {
        poId = Long.parseLong(poIdStr.trim());

    } catch (NumberFormatException e) {
        out.println("<script>alert('잘못된 발주 번호입니다.'); history.back();</script>");
        return;
    }

    if (poId <= 0) {
        out.println("<script>alert('유효하지 않은 발주 번호입니다.'); history.back();</script>");
        return;
    }

    // 사유 길이 제한 검사
    if (reason != null && reason.trim().length() > 500) {
        out.println("<script>alert('사유는 500자 이내로 입력하세요.'); history.back();</script>");
        return;
    }

    // 수정: 실제 존재하는 날짜인지 검사
    Timestamp expectedAt = null;

    if ("APPROVE".equals(action)
            || "UPDATE_EXPECTED".equals(action)) {

        if (expectedStr == null
                || !expectedStr.trim().matches("\\d{4}-\\d{2}-\\d{2}")) {

            out.println("<script>alert('납품 예정일을 올바르게 입력하세요.'); history.back();</script>");
            return;
        }

        try {
            LocalDate expectedDate = LocalDate.parse(expectedStr.trim());

            if (expectedDate.getYear() <= 0) {
                throw new IllegalArgumentException();
            }

            expectedAt = Timestamp.valueOf(
                expectedDate.atStartOfDay()
            );

        } catch (Exception e) {
            out.println("<script>alert('유효하지 않은 납품 예정일입니다.'); history.back();</script>");
            return;
        }
    }

    PurchaseOrderDAO dao = PurchaseOrderDAO.getInstance();

    // 2. 공급업체 상품 준비
    // APPROVED -> PREPARING
    if ("PREPARE".equals(action)) {

        if (permission != 2) {
            out.println("<script>alert('공급업체 권한이 필요합니다.'); history.back();</script>");
            return;
        }

        int result = dao.prepareOrder(poId, userId);

        if (result == 1) {

            out.println("<script>alert('상품 준비 상태로 변경되었습니다.'); location.href='orderDetail.jsp?po_id="
                    + poId + "';</script>");

        } else if (result == -2) {

            out.println("<script>alert('소속 공급업체 권한이 유효하지 않습니다.'); history.back();</script>");

        } else if (result == 0) {

            out.println("<script>alert('승인된 소속 업체의 발주만 준비 처리할 수 있습니다.'); history.back();</script>");

        } else {

            out.println("<script>alert('상품 준비 처리 중 오류가 발생했습니다.'); history.back();</script>");
        }

        return;
    }

    // 3. 상태 변경 및 활동 로그 저장 트랜잭션

    Connection conn = null;
    boolean oldAutoCommit = true;
    boolean rollbackFailed = false;

    // 수정: 사용자에게 출력할 안전한 오류 메시지
    String errorMsg = null;

    try {
        conn = DBConnection.getInstance().getConnection();

        oldAutoCommit = conn.getAutoCommit();
        conn.setAutoCommit(false);

        int updated = 0;
        String logDesc = "";

        // 발주 승인
        if ("APPROVE".equals(action)) {

            if (permission != 1
                    || !dao.isValidActor(conn, userId, 1, null)) {

                errorMsg = "유효한 관리자 권한이 필요합니다.";
                throw new Exception(errorMsg);
            }

            updated = dao.approveOrder(
                conn, poId, userId, expectedAt
            );

            logDesc = "발주 승인 (납품예정일: "
                    + expectedStr.trim() + ")";

        // 발주 반려
        } else if ("REJECT".equals(action)) {

            if (permission != 1
                    || !dao.isValidActor(conn, userId, 1, null)) {

                errorMsg = "유효한 관리자 권한이 필요합니다.";
                throw new Exception(errorMsg);
            }

            if (reason == null || reason.trim().isEmpty()) {
                errorMsg = "반려 사유를 입력하세요.";
                throw new Exception(errorMsg);
            }

            updated = dao.rejectOrder(
                conn, poId, userId, reason.trim()
            );

            logDesc = "발주 반려 (사유: "
                    + reason.trim() + ")";

        // 공급 불가 거절
        } else if ("SUPPLIER_REJECT".equals(action)) {

            if (permission != 2) {
                errorMsg = "공급업체 권한이 필요합니다.";
                throw new Exception(errorMsg);
            }

            // 수정: 세션이 아닌 DB에서 소속 공급업체 조회
            long supplyId = dao.getManagerSupplyId(conn, userId);

            if (supplyId <= 0) {
                errorMsg = "소속 공급업체 정보를 찾을 수 없습니다.";
                throw new Exception(errorMsg);
            }

            // 현재 계정 상태, 권한, 소속 검사
            if (!dao.isValidActor(conn, userId, 2, supplyId)) {

                errorMsg = "유효한 공급업체 담당자 계정이 아닙니다.";
                throw new Exception(errorMsg);
            }

            if (reason == null || reason.trim().isEmpty()) {
                errorMsg = "거절 사유를 입력하세요.";
                throw new Exception(errorMsg);
            }

            updated = dao.supplierRejectOrder(
                conn, poId, supplyId, reason.trim()
            );

            logDesc = "공급업체 공급 불가 거절 (사유: "
                    + reason.trim() + ")";

        // 발송 전 발주 취소
        } else if ("CANCEL".equals(action)) {

            if (permission != 1
                    || !dao.isValidActor(conn, userId, 1, null)) {

                errorMsg = "유효한 관리자 권한이 필요합니다.";
                throw new Exception(errorMsg);
            }

            if (reason == null || reason.trim().isEmpty()) {
                errorMsg = "취소 사유를 입력하세요.";
                throw new Exception(errorMsg);
            }

            updated = dao.cancelOrderBeforeShip(
                conn, poId, reason.trim()
            );

            logDesc = "발송 전 발주 취소 (사유: "
                    + reason.trim() + ")";

        // 발송 후 발주 종료
        } else if ("CLOSE".equals(action)) {

            if (permission != 1
                    || !dao.isValidActor(conn, userId, 1, null)) {

                errorMsg = "유효한 관리자 권한이 필요합니다.";
                throw new Exception(errorMsg);
            }

            if (reason == null || reason.trim().isEmpty()) {
                errorMsg = "종료 사유를 입력하세요.";
                throw new Exception(errorMsg);
            }

            updated = dao.closeOrderAfterShip(
                conn, poId, reason.trim()
            );

            logDesc = "발송 후 발주 종료 (사유: "
                    + reason.trim() + ")";

        // 납품 일정 변경
        } else if ("UPDATE_EXPECTED".equals(action)) {

            if (permission != 1
                    || !dao.isValidActor(conn, userId, 1, null)) {

                errorMsg = "유효한 관리자 권한이 필요합니다.";
                throw new Exception(errorMsg);
            }

            // 수정: 기존 납품 예정일을 DB에서 조회
            Timestamp oldExpected = dao.getExpectedDate(conn, poId);

            String safeOld = oldExpected != null
                    ? oldExpected.toLocalDateTime()
                                 .toLocalDate().toString()
                    : "미정";

            updated = dao.updateExpectedDate(
                conn, poId, expectedAt
            );

            logDesc = "납품 예정일 변경 ("
                    + safeOld + " -> "
                    + expectedStr.trim() + ")";

        } else {

            errorMsg = "지원하지 않는 처리 요청입니다.";
            throw new Exception(errorMsg);
        }

       
        // 상태 변경 성공 여부 확인
        if (updated != 1) {
            if ("SUPPLIER_REJECT".equals(action) || "CANCEL".equals(action)) {
                errorMsg = "발송 전 상태이면서 취소되지 않은 배송이 없는 경우에만 처리할 수 있습니다.";
            } else if ("CLOSE".equals(action)) {
                errorMsg = "취소된 배송 기록이 있고 유효 배송 및 미해결 업무 문제가 없는 발송 건만 종료할 수 있습니다.";
            } else {
                errorMsg = "현재 발주 상태 또는 조건에서는 해당 작업을 처리할 수 없습니다.";
            }
            throw new Exception(errorMsg);
        }

        // 활동 로그 길이 제한
        if (logDesc.length() > 700) {
            logDesc = logDesc.substring(0, 700);
        }

        // 활동 로그 저장
        int logInserted = dao.insertActivityLog(
            conn,
            userId,
            action,
            "PURCHASE_ORDER",
            String.valueOf(poId),
            logDesc
        );

        if (logInserted != 1) {

            errorMsg = "활동 로그 기록에 실패했습니다.";
            throw new Exception(errorMsg);
        }

        // 발주 상태 변경 및 활동 로그 저장 확정
        conn.commit();

        out.println("<script>alert('정상 처리되었습니다.'); location.href='orderDetail.jsp?po_id="
                + poId + "';</script>");

    } catch (Exception e) {

        // 실패 시 변경 내용 전체 취소
        if (conn != null) {

            try {
                conn.rollback();

            } catch (SQLException ex) {
                rollbackFailed = true;
                ex.printStackTrace();
            }
        }

        // 수정: 내부 오류는 서버 콘솔에 기록
        e.printStackTrace();

        // 수정: 사용자에게 DB 내부 오류 메시지를 출력하지 않음
        if (errorMsg == null) {
            errorMsg = "발주 처리 중 오류가 발생했습니다.";
        }

        out.println("<script>alert('" + errorMsg
                + "'); history.back();</script>");

    } finally {

        if (conn != null) {

            try {
                // 롤백 실패 시 자동 커밋 복원으로 인한
                // 의도하지 않은 커밋 방지
                if (!rollbackFailed) {
                    conn.setAutoCommit(oldAutoCommit);
                }

            } catch (SQLException e) {
                e.printStackTrace();

            } finally {

                try {
                    conn.close();

                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }
%>