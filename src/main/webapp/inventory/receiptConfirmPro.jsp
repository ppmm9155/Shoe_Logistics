<%@page import="user.bean.StorageManagerBean"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="common.AuthCheck"%>
<%@page import="inventory.bean.ReceiptBean"%>
<%@page import="inventory.dao.StockIODAO"%>
<%@page import="shipment.dao.OrderIssueDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
	//
    StorageManagerDAO sdao = StorageManagerDAO.getInstance();
    StockIODAO stockDao = StockIODAO.getInstance();

    StorageManagerBean sbean = null;
    ReceiptBean rb = null;

    // 로그인 user_id
    String user_id = (String) session.getAttribute("user_id");
    String getContextPath = request.getContextPath();

    String msg = null;
    String url = null;

    // 입고 검수 파라미터
    long po_id = 0;
    long actual_product_id = 0;
    long actual_storage_id = 0;
    long actual_quantity = 0;

    // 로그인 여부 확인
    if(user_id == null || user_id.isBlank()){

        msg = "로그인이 필요합니다";
        url = getContextPath + "/user/login.jsp";

    }

    // 권한 검사
    // 담당 창고 관리자만 검수 및 입고 확정 가능
    else if(!AuthCheck.hasPermission(user_id, 3)){
        msg = "창고 관리자만 입고 처리할 수 있습니다";
        url = getContextPath + "/common/dashboard.jsp";

    }
	
    // 담당 창고 조회
    else{
        sbean = sdao.getStorageManager(user_id);

        if(sbean == null){

            msg = "담당하는 창고가 없습니다";
            url = getContextPath + "/common/dashboard.jsp";

        }
    }


    // 입고 검수 파라미터 유효성 검사
    //if안이라서 전역으로함 변수선언함
    if(msg == null){

        try{

            po_id = Long.parseLong(request.getParameter("po_id"));

            actual_product_id = Long.parseLong(request.getParameter("actual_product_id"));

            actual_storage_id = Long.parseLong(request.getParameter("actual_storage_id"));

            actual_quantity = Long.parseLong(request.getParameter("actual_quantity"));

            // 파라미터 유효성 검사
            if(po_id <= 0 || actual_product_id <= 0 || actual_storage_id <= 0 
            	|| actual_quantity < 0){

                msg = "잘못된 입고 검수 정보입니다";
                url = getContextPath + "/inventory/receiptList.jsp";

            }

        }catch(Exception e){

            msg = "잘못된 입고 검수 정보입니다";
            url = getContextPath + "/inventory/receiptList.jsp";

        }
    }


    /*
     *  담당 창고의 입고 대상 재조회
     * getReceiptDetailByStorage() 사용
     */
     if(msg == null){
    	 rb = stockDao.getReceiptDetailByStorage(po_id, sbean.getStorage_id());
    	 
		 if(rb == null){
			 msg = "입고 가능한 발주가 아닙니다";
		     url = getContextPath + "/inventory/receiptList.jsp";
		 }
    	 
     }
	

    /*
     *  입고 검수
     *
     * DB의 발주 상품 번호와 실제 상품 번호 비교
     * DB의 발주 창고 번호와 실제 창고 번호 비교
     * DB의 발주 수량과 실제 도착 수량 비교
     *
     */
	// 입고 검수 결과
	boolean flag = false;

	// 이전 검사에서 문제가 없는 경우에만 검수
	if(msg == null) {

		// 발주 상품, 창고, 수량과 실제 도착 정보 비교
		if(rb.getProduct_id() == actual_product_id 
			&& rb.getStorage_id() == actual_storage_id
			&& rb.getOrder_quantity() == actual_quantity){
			
			flag = true;

		}else{
			flag = false;
		}
	}
	
	/*
	 *  미해결 업무 문제 및 중복 입고 검사
	 */
	// 미해결 업무 문제 확인
	OrderIssueDAO issueDao = OrderIssueDAO.getInstance();

	// 유효성 검사 및 입고 검수를 통과한 경우
	if(msg == null && flag){
		if(issueDao.hasUnresolvedIssue(po_id)){
			msg = "미해결 업무 문제가 있거나 문제 조회에 실패했습니다";
			url = getContextPath + "/inventory/receiptList.jsp";

	     }
	 }

	/*
	 *  입고 확정 및 보류 처리
	 *
	 * 검수 일치 : 입고 확정 트랜잭션
	 * 검수 불일치 : 입고 보류 및 업무 문제 등록
	 *
	 * 구현 예정
	 */

	// 유효성 검사 실패 공통 처리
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