<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Timestamp" %>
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
    Object supplyObj = session.getAttribute("supply_id");

    if (userId == null || userId.trim().isEmpty() || permission == null) {
        out.println("<script>alert('로그인이 필요합니다.'); location.href='../user/login.jsp';</script>");
        return;
    }

    String action = request.getParameter("action");
    String poIdStr = request.getParameter("po_id");
    String reason = request.getParameter("decision_reason");
    String expectedStr = request.getParameter("expected_at"); // YYYY-MM-DD

    if (action == null || action.trim().isEmpty() || poIdStr == null || poIdStr.trim().isEmpty()) {
        out.println("<script>alert('필수 요청 정보가 누락되었습니다.'); history.back();</script>");
        return;
    }

    long poId = 0;
    try {
        poId = Long.parseLong(poIdStr.trim());
    } catch (Exception e) {
        out.println("<script>alert('잘못된 발주 번호입니다.'); history.back();</script>");
        return;
    }

    if (poId <= 0) {
        out.println("<script>alert('유효하지 않은 발주 번호입니다.'); history.back();</script>");
        return;
    }

    // 사유 길이 제한 검증 (DB VARCHAR2(1500) 초과 방지)
    if (reason != null && reason.trim().length() > 500) {
        out.println("<script>alert('사유는 500자 이내로 입력하세요.'); history.back();</script>");
        return;
    }

    PurchaseOrderDAO dao = PurchaseOrderDAO.getInstance();

    // 2. 공급업체 상품 준비 (PREPARE: APPROVED -> PREPARING)
    if ("PREPARE".equals(action)) {
        if (permission != 2) {
            out.println("<script>alert('공급업체 권한이 필요합니다.'); history.back();</script>");
            return;
        }

        int result = dao.prepareOrder(poId, userId);

        if (result == 1) {
            out.println("<script>alert('상품 준비 상태로 변경되었습니다.'); location.href='orderDetail.jsp?po_id=" + poId + "';</script>");
        } else if (result == -2) {
            out.println("<script>alert('소속 공급업체 권한이 유효하지 않습니다.'); history.back();</script>");
        } else if (result == 0) {
            out.println("<script>alert('승인된 소속 업체의 발주만 준비 처리할 수 있습니다.'); history.back();</script>");
        } else {
            out.println("<script>alert('상품 준비 처리 중 오류가 발생했습니다.'); history.back();</script>");
        }
        return;
    }

    // 3. 상태 전이 + 활동 로그(activity_logs) 동시 저장 트랜잭션
    Connection conn = null;
    boolean oldAutoCommit = true;

    try {
        conn = DBConnection.getInstance().getConnection();
        oldAutoCommit = conn.getAutoCommit();
        conn.setAutoCommit(false);

        int updated = 0;
        String logDesc = "";

        if ("APPROVE".equals(action)) {
            if (permission != 1 || !dao.isValidActor(conn, userId, 1, null)) {
                throw new Exception("유효한 관리자 권한이 필요합니다.");
            }
            if (expectedStr == null || !expectedStr.trim().matches("\\d{4}-\\d{2}-\\d{2}")) {
                throw new Exception("납품 예정일(YYYY-MM-DD)을 올바르게 입력하세요.");
            }

            Timestamp expectedAt = Timestamp.valueOf(expectedStr.trim() + " 00:00:00");
            updated = dao.approveOrder(conn, poId, userId, expectedAt);
            logDesc = "발주 승인 (납품예정일: " + expectedStr.trim() + ")";

        } else if ("REJECT".equals(action)) {
            if (permission != 1 || !dao.isValidActor(conn, userId, 1, null)) {
                throw new Exception("유효한 관리자 권한이 필요합니다.");
            }
            if (reason == null || reason.trim().isEmpty()) {
                throw new Exception("반려 사유를 입력하세요.");
            }

            updated = dao.rejectOrder(conn, poId, userId, reason.trim());
            logDesc = "발주 반려 (사유: " + reason.trim() + ")";

        } else if ("SUPPLIER_REJECT".equals(action)) {
            if (permission != 2 || supplyObj == null) {
                throw new Exception("공급업체 권한이 필요합니다.");
            }
            long supplyId = 0;
            try {
                supplyId = Long.parseLong(String.valueOf(supplyObj));
            } catch (Exception e) {
                throw new Exception("유효하지 않은 공급업체 세션입니다.");
            }
            if (!dao.isValidActor(conn, userId, 2, supplyId)) {
                throw new Exception("유효한 공급업체 담당자 계정이 아닙니다.");
            }
            if (reason == null || reason.trim().isEmpty()) {
                throw new Exception("거절 사유를 입력하세요.");
            }

            updated = dao.supplierRejectOrder(conn, poId, supplyId, reason.trim());
            logDesc = "공급업체 공급 불가 거절 (사유: " + reason.trim() + ")";

        } else if ("CANCEL".equals(action)) {
            if (permission != 1 || !dao.isValidActor(conn, userId, 1, null)) {
                throw new Exception("유효한 관리자 권한이 필요합니다.");
            }
            if (reason == null || reason.trim().isEmpty()) {
                throw new Exception("취소 사유를 입력하세요.");
            }

            updated = dao.cancelOrderBeforeShip(conn, poId, reason.trim());
            logDesc = "발송 전 발주 취소 (사유: " + reason.trim() + ")";

        } else if ("CLOSE".equals(action)) {
            if (permission != 1 || !dao.isValidActor(conn, userId, 1, null)) {
                throw new Exception("유효한 관리자 권한이 필요합니다.");
            }
            if (reason == null || reason.trim().isEmpty()) {
                throw new Exception("종료 사유를 입력하세요.");
            }

            updated = dao.closeOrderAfterShip(conn, poId, reason.trim());
            logDesc = "발송 후 발주 종료 (사유: " + reason.trim() + ")";

        } else if ("UPDATE_EXPECTED".equals(action)) {
            if (permission != 1 || !dao.isValidActor(conn, userId, 1, null)) {
                throw new Exception("유효한 관리자 권한이 필요합니다.");
            }
            if (expectedStr == null || !expectedStr.trim().matches("\\d{4}-\\d{2}-\\d{2}")) {
                throw new Exception("변경할 납품 예정일(YYYY-MM-DD)을 올바르게 입력하세요.");
            }

            Timestamp newExpectedAt = Timestamp.valueOf(expectedStr.trim() + " 00:00:00");
            String oldExpected = request.getParameter("old_expected_at");
            String safeOld = (oldExpected != null && !oldExpected.trim().isEmpty()) ? oldExpected.trim() : "미정";

            updated = dao.updateExpectedDate(conn, poId, newExpectedAt);
            logDesc = "납품 예정일 변경 (" + safeOld + " -> " + expectedStr.trim() + ")";

        } else {
            throw new Exception("지원하지 않는 처리 요청입니다.");
        }

        if (updated != 1) {
            throw new Exception("현재 발주 상태 또는 조건에서는 해당 작업을 처리할 수 없습니다.");
        }

        if (logDesc.length() > 700) {
            logDesc = logDesc.substring(0, 700);
        }

        int logInserted = dao.insertActivityLog(conn, userId, action, "PURCHASE_ORDER", String.valueOf(poId), logDesc);
        if (logInserted != 1) {
            throw new Exception("활동 로그 기록에 실패했습니다.");
        }

        conn.commit();
        out.println("<script>alert('정상 처리되었습니다.'); location.href='orderDetail.jsp?po_id=" + poId + "';</script>");

    } catch (Exception e) {
        if (conn != null) {
            try {
                conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
        }
        String rawMsg = (e.getMessage() != null) ? e.getMessage() : "처리 중 오류가 발생했습니다.";
        String safeMsg = rawMsg.replace("\\", "\\\\")
                               .replace("'", "\\'")
                               .replace("\"", "\\\"")
                               .replace("\r", "")
                               .replace("\n", " ");
        out.println("<script>alert('" + safeMsg + "'); history.back();</script>");
    } finally {
        if (conn != null) {
            try {
                conn.setAutoCommit(oldAutoCommit);
                conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
%>