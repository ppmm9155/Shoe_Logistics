<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="common.AuthCheck" %>
<%@ page import="common.DBConnection" %>
<%@ page import="user.bean.StorageManagerBean" %>
<%@ page import="user.dao.StorageManagerDAO" %>
<%@ page import="inventory.bean.StockIOBean" %>
<%@ page import="inventory.dao.StockIODAO" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%
    request.setCharacterEncoding("UTF-8");

    // 1. POST 방식 검사
    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendRedirect(request.getContextPath() + "/inventory/outboundForm.jsp");
        return;
    }

    // 2. 로그인 및 창고 관리자(권한 3) 검사
    String user_id = (String) session.getAttribute("user_id");
    if (user_id == null || user_id.isBlank()) {
        response.sendRedirect(request.getContextPath() + "/user/login.jsp");
        return;
    }
    if (!AuthCheck.hasPermission(user_id, 3)) {
%>
<script type="text/javascript">
    alert("창고 관리자만 접근할 수 있음.");
    location.href = "<%= request.getContextPath() %>/common/dashboard.jsp";
</script>
<%
        return;
    }

    // 3. 중복 제출 방지 토큰 검사 (새로고침·더블클릭 중복 차감 차단)
    String sessionToken = (String) session.getAttribute("outboundToken");
    String paramToken = request.getParameter("outboundToken");
    session.removeAttribute("outboundToken");

    if (sessionToken == null || paramToken == null || !sessionToken.equals(paramToken)) {
%>
<script type="text/javascript">
    alert("이미 처리되었거나 유효하지 않은 요청이다.");
    location.href = "<%= request.getContextPath() %>/inventory/outboundForm.jsp";
</script>
<%
        return;
    }

    // 4. 담당 창고 검증 (파라미터 조작 방어)
    StorageManagerBean managerBean = StorageManagerDAO.getInstance().getStorageManager(user_id);
    if (managerBean == null) {
%>
<script type="text/javascript">
    alert("배정된 담당 창고가 없는데?.");
    location.href = "<%= request.getContextPath() %>/common/dashboard.jsp";
</script>
<%
        return;
    }

    long storageId = managerBean.getStorage_id();
    long paramStorageId = 0;
    long productId = 0;
    long outboundQuantity = 0;

    try {
        paramStorageId = Long.parseLong(request.getParameter("storage_id"));
        productId = Long.parseLong(request.getParameter("product_id"));
        outboundQuantity = Long.parseLong(request.getParameter("outbound_quantity"));
    } catch (Exception e) {
%>
<script type="text/javascript">
    alert("상품 또는 출고 수량 입력값이 올바르지 않는데?.");
    history.back();
</script>
<%
        return;
    }

    if (storageId != paramStorageId) {
%>
<script type="text/javascript">
    alert("본인 담당 창고의 재고만 출고가능.");
    history.back();
</script>
<%
        return;
    }

    String destination = request.getParameter("destination");
    String reason = request.getParameter("reason");

    if (outboundQuantity <= 0
            || destination == null || destination.trim().isEmpty()
            || reason == null || reason.trim().isEmpty()) {
%>
<script type="text/javascript">
    alert("필수 항목(출고 수량, 목적지, 사유)을 모두 입력해주세여.");
    history.back();
</script>
<%
        return;
    }

    if (destination.trim().length() > 500 || reason.trim().length() > 500) {
%>
<script type="text/javascript">
    alert("목적지와 사유는 500자 이내로 입력하세요.");
    history.back();
</script>
<%
        return;
    }

    // 5. StockIOBean 세팅
    StockIOBean bean = new StockIOBean();
    bean.setStorage_id(storageId);
    bean.setProduct_id(productId);
    bean.setUser_id(user_id);
    bean.setIo_type("OUT");
    bean.setQuantity(outboundQuantity);
    bean.setDestination(destination.trim());
    bean.setReason(reason.trim());

    // 6. 단일 트랜잭션으로 재고 차감 + 출고 이력 등록 실행
    Connection conn = null;
    boolean oldAutoCommit = true;

    try {
        conn = DBConnection.getInstance().getConnection();
        oldAutoCommit = conn.getAutoCommit();
        conn.setAutoCommit(false);

        int result = StockIODAO.getInstance().confirmOutbound(conn, bean);

        if (result == -1) {
            throw new Exception("현재 보유 재고가 부족함 출고 못함.");
        }
        if (result != 1) {
            throw new Exception("출고 기록 저장에 실패~.");
        }

        conn.commit();
%>
<script type="text/javascript">
    alert("출고가 확정되었습니다. (재고 차감 완료~)");
    location.href = "<%= request.getContextPath() %>/inventory/inventoryList.jsp";
</script>
<%
    } catch (Exception e) {
        if (conn != null) {
            try {
                conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
        }
        String rawMsg = (e.getMessage() != null) ? e.getMessage() : "출고 처리 중 오류가 발생했습니다.";
        String safeMsg = rawMsg.replace("\\", "\\\\")
                               .replace("'", "\\'")
                               .replace("\"", "\\\"")
                               .replace("\r", "")
                               .replace("\n", " ");
%>
<script type="text/javascript">
    alert("<%= safeMsg %>");
    history.back();
</script>
<%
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