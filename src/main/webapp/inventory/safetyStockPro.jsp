<%@page import="common.AuthCheck"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="user.bean.StorageManagerBean"%>
<%@page import="inventory.dao.InventoryDAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%

    request.setCharacterEncoding("UTF-8");

    // 로그인 사용자
    String user_id = (String) session.getAttribute("user_id");

    String getContextPath = request.getContextPath();

    String msg = null;
    String url = null;

    InventoryDAO idao = InventoryDAO.getInstance();
    StorageManagerDAO smdao = StorageManagerDAO.getInstance();

    StorageManagerBean sbean = null;

    // 안전 재고 변경 파라미터
    long storage_id = 0;
    long product_id = 0;
    long safety_stock = 0;

    // 로그인 확인
    if(user_id == null || user_id.isBlank()){

        msg = "로그인이 필요합니다";
        url = getContextPath + "/user/login.jsp";

    }

    // 창고 관리자 권한 검사
    else if(!AuthCheck.hasPermission(user_id, 3)){

        msg = "창고 관리자만 안전 재고를 변경할 수 있습니다";
        url = getContextPath + "/common/dashboard.jsp";

    }

    // 변경 요청 방식 검사
    else if(!"POST".equals(request.getMethod())){

        msg = "잘못된 요청입니다";
        url = getContextPath + "/inventory/inventoryList.jsp";

    }

    // 담당 창고 조회
    else{

        sbean = smdao.getStorageManager(user_id);

        if(sbean == null || sbean.getStorage_id() <= 0){

            msg = "담당하는 창고가 없습니다";
            url = getContextPath + "/common/dashboard.jsp";

        }

    }
    
    // 로그인 및 권한검사 끝

    // 파라미터 가져오기
	if(msg == null){
    	try{
        	storage_id = Long.parseLong(request.getParameter("storage_id"));
        	product_id = Long.parseLong(request.getParameter("product_id"));
        	safety_stock = Long.parseLong(request.getParameter("safety_stock"));

    	}catch(NumberFormatException e){
        	msg = "잘못된 요청입니다";
        	url = getContextPath + "/inventory/inventoryList.jsp";

    	}

	}

    //요청한 창고와 담당 창고 일치 여부 검사
    if(msg == null){

        if(sbean.getStorage_id() != storage_id){

            msg = "담당 창고의 안전 재고만 변경할 수 있습니다";
            url = getContextPath + "/inventory/inventoryList.jsp";

        }

    }

    //안전 재고 기준 변경
    if(msg == null){

        int cnt = -1;

        cnt = idao.updateSafetyStock(
                storage_id,
                product_id,
                safety_stock,
                user_id
        );

        // 안전 재고 변경 성공
        if(cnt == 1){

            msg = "안전 재고가 정상적으로 변경되었습니다";

            url = getContextPath
                + "/inventory/inventoryDetail.jsp?storage_id="
                + storage_id + "&product_id=" + product_id;

        }

        // 변경 대상 없음 또는 권한 검사 실패
        else if(cnt == 0){

            msg = "변경할 수 없는 재고 정보입니다";
            url = getContextPath + "/inventory/inventoryList.jsp";

        }

        // 안전 재고 변경 실패
        else{

            msg = "안전 재고 변경에 실패했습니다";
            url = getContextPath + "/inventory/inventoryList.jsp";

        }

    }

    //결과 안내 및 화면 이동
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