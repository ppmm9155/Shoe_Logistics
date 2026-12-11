<%@page import="user.bean.StorageManagerBean"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="common.AuthCheck"%>
<%@page import="inventory.dao.StockIODAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

    // POST
    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendError(405);
        return;
    }

    StorageManagerDAO sdao = StorageManagerDAO.getInstance();
    StockIODAO stockDao = StockIODAO.getInstance();

    StorageManagerBean sbean = null;

    // 로그인 사용자 ID
    String user_id = (String) session.getAttribute("user_id");

    String getContextPath = request.getContextPath();

    String msg = null;
    String url = null;

    // 입고 검수 파라미터
    long po_id = 0;
    long actual_product_id = 0;
    long actual_storage_id = 0;
    long actual_quantity = 0;

    // 일반 검수 및 실제 불일치 등록 요청 구분
    String action = request.getParameter("action");

    // 실제 검수 불일치 확정 여부
    boolean confirmMismatch = false;


    // 로그인 여부 확인
    if (user_id == null || user_id.isBlank()) {

        msg = "로그인이 필요합니다";
        url = getContextPath + "/user/login.jsp";

    }

    // 창고 관리자 권한 검사
    else if (!AuthCheck.hasPermission(user_id, 3)) {

        msg = "창고 관리자만 입고 처리할 수 있습니다";
        url = getContextPath + "/common/dashboard.jsp";

    }

    // 담당 창고 조회
    else {

        sbean = sdao.getStorageManager(user_id);

        if (sbean == null || sbean.getStorage_id() <= 0) {

            msg = "담당하는 창고가 없습니다";
            url = getContextPath + "/common/dashboard.jsp";

        }

    }


    // 입고 검수 파라미터 유효성 검사
    if (msg == null) {

        try {

            po_id = Long.parseLong(request.getParameter("po_id"));

            actual_product_id = Long.parseLong(request.getParameter("actual_product_id"));

            actual_storage_id = Long.parseLong(request.getParameter("actual_storage_id"));

            actual_quantity = Long.parseLong(request.getParameter("actual_quantity"));


        } catch (NumberFormatException e) {
            msg = "잘못된 입고 검수 정보입니다";
            url = getContextPath
                    + "/inventory/receiptList.jsp";

        }

    }


    // 검수 요청 유형 검사
    if (msg == null) {

        // 일반 검수 및 입고 확정 요청
        if ("check".equals(action)) {

            confirmMismatch = false;

        }

        // 실제 검수 불일치 문제 등록 요청
        else if ("reportMismatch".equals(action)) {

            confirmMismatch = true;

        }

        // 잘못된 요청
        else {
            msg = "잘못된 입고 처리 요청입니다";
            url = getContextPath + "/inventory/receiptList.jsp";

        }

    }


    // 입고 확정 및 보류 처리
    if (msg == null) {

        int cnt = -1;

        try {

            // 입고 확정 트랜잭션 메서드 호출
            cnt = stockDao.confirmReceipt(
                    po_id,
                    sbean.getStorage_id(),
                    actual_product_id,
                    actual_storage_id,
                    actual_quantity,
                    user_id,
                    confirmMismatch
            );


            // 정상 입고 확정
            if (cnt == 1) {

                msg = "입고가 정상적으로 완료되었습니다";

                url = getContextPath
                        + "/inventory/receiptList.jsp";

            }


            // 실제 검수 불일치로 업무 문제 등록 또는 기존 문제 존재
            else if (cnt == -2) {

                msg = "검수 불일치로 입고가 보류되었습니다. "
                    + "관리자가 업무 문제를 해결한 후 다시 검수해 주세요.";

                url = getContextPath
                        + "/inventory/receiptDetail.jsp?po_id="
                        + po_id;

            }


            // 검수 불일치 발견
            // 업무 문제를 바로 등록하지 않고 재검수 기회 제공
            else if (cnt == -3) {

                // 검수 불일치 여부 전달
                request.setAttribute("mismatchPreview", true);

                // 기존 입력 상품 번호 전달
                request.setAttribute("previewProductId", actual_product_id);

                // 기존 입력 창고 번호 전달
                request.setAttribute("previewStorageId", actual_storage_id);

                // 기존 입력 수량 전달
                request.setAttribute("previewQuantity", actual_quantity);

                // 기존 입력값을 유지하면서 입고 상세 화면으로 이동
                request.getRequestDispatcher("/inventory/receiptDetail.jsp").forward(request, response);

                return;

            }


            // 미해결 업무 문제가 존재하는 경우
            else if (cnt == -4) {

                msg = "미해결 업무 문제가 있습니다. "
                    + "관리자가 문제를 해결한 후 다시 검수해 주세요.";

                url = getContextPath
                        + "/inventory/receiptDetail.jsp?po_id="
                        + po_id;

            }


            // 문제 등록 요청이지만 재검수 결과가 일치하는 경우
            else if (cnt == -5) {

                msg = "현재 검수 결과가 일치합니다. "
                    + "다시 입고 검수를 진행해 주세요.";

                url = getContextPath
                        + "/inventory/receiptDetail.jsp?po_id="
                        + po_id;

            }


            // 기타 입고 처리 실패
            else {
                msg = "입고 처리에 실패했습니다";

                url = getContextPath
                        + "/inventory/receiptList.jsp";

            }

        } catch (Exception e) {

            e.printStackTrace();

            msg = "입고 처리 중 오류가 발생했습니다";

            url = getContextPath
                    + "/inventory/receiptList.jsp";

        }

    }


    // 입고 처리 결과 공통 안내 및 화면 이동
    if (msg != null) {
%>

    <script type="text/javascript">
        alert("<%=msg%>");

        location.href = "<%=url%>";
    </script>

<%
        return;
    }
%>