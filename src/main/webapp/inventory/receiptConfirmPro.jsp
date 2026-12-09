<%@page import="user.bean.StorageManagerBean"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="common.AuthCheck"%>
<%@page import="inventory.dao.StockIODAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%

    request.setCharacterEncoding("UTF-8");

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

    // 1. 로그인 여부 확인
    if(user_id == null || user_id.isBlank()){

        msg = "로그인이 필요합니다";
        url = getContextPath + "/user/login.jsp";

    }

    // 2. 창고 관리자 권한 검사
    else if(!AuthCheck.hasPermission(user_id, 3)){

        msg = "창고 관리자만 입고 처리할 수 있습니다";
        url = getContextPath + "/common/dashboard.jsp";

    }

    // 3. 담당 창고 조회
    else{

        sbean = sdao.getStorageManager(user_id);

        if(sbean == null || sbean.getStorage_id() <= 0){

            msg = "담당하는 창고가 없습니다";
            url = getContextPath + "/common/dashboard.jsp";

        }

    }

    // 4. 입고 검수 파라미터 유효성 검사
    if(msg == null){

        try{

            po_id = Long.parseLong(request.getParameter("po_id"));

            actual_product_id = Long.parseLong(
                    request.getParameter("actual_product_id"));

            actual_storage_id = Long.parseLong(
                    request.getParameter("actual_storage_id"));

            actual_quantity = Long.parseLong(
                    request.getParameter("actual_quantity"));

            // 파라미터 유효성 검사
            if(po_id <= 0 || actual_product_id <= 0
                    || actual_storage_id <= 0
                    || actual_quantity < 0){

                msg = "잘못된 입고 검수 정보입니다";
                url = getContextPath + "/inventory/receiptList.jsp";

            }

        }catch(Exception e){

            msg = "잘못된 입고 검수 정보입니다";
            url = getContextPath + "/inventory/receiptList.jsp";

        }

    }

    // 5. 입고 확정 및 보류 처리
    if(msg == null){

        int cnt = -1;

        try{

            // 입고 확정 트랜잭션 메서드 호출
            cnt = stockDao.confirmReceipt(
                    po_id,
                    sbean.getStorage_id(),
                    actual_product_id,
                    actual_storage_id,
                    actual_quantity,
                    user_id
            );

            // 정상 입고 확정
            if(cnt == 1){

                msg = "입고가 정상적으로 완료되었습니다";
                url = getContextPath + "/inventory/receiptList.jsp";

            }

            // 검수 불일치로 입고 보류
            else if(cnt == -2){

                msg = "검수 불일치로 입고가 보류되었습니다";

                url = getContextPath
                    + "/inventory/receiptDetail.jsp?po_id=" + po_id;

            }

            // 입고 처리 실패
            else{

                msg = "입고 처리에 실패했습니다";
                url = getContextPath + "/inventory/receiptList.jsp";

            }

        }catch(Exception e){

            e.printStackTrace();

            msg = "입고 처리 중 오류가 발생했습니다";
            url = getContextPath + "/inventory/receiptList.jsp";

        }

    }

    // 6. 입고 처리 결과 공통 안내 및 화면 이동
    if(msg != null){

%>

    <script type="text/javascript">
        alert("<%=msg%>");
        location.href = "<%=url%>";
    </script>

<%

        return;

    }

%>