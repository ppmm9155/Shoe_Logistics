<%@page import="user.bean.StorageManagerBean"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="common.AuthCheck"%>
<%@page import="inventory.bean.ReceiptBean"%>
<%@page import="inventory.dao.StockIODAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
	// 입고 상세내역 일단 권한 검사부터하고 나서 조회
	
	StorageManagerDAO sdao = StorageManagerDAO.getInstance();
	
	//
	StorageManagerBean sbean = null;

	//일단 권한검사 및 사용자가 로그인했는지 검사부터 우선
	String user_id = (String) session.getAttribute("user_id");
	String getContextPath = request.getContextPath();
	
	
	
	String msg = null;
	String url = null;
	
	
	//로그인 여부 확인
	if(user_id == null || user_id.isBlank()){
		msg = "로그인이 필요합니다";
		url = getContextPath+"/user/"+"login.jsp";
	}
	
	// 담당 창고 관리자 인지 확인해야함 담당 창고 관리자 인지 먼저 DB에서 조회해야하나 혹은 알수있는 방법이있나
	// 관리자와 담당 창고 관리자만 조회가능
	else if(!AuthCheck.hasPermission(user_id, 1)
			&& !AuthCheck.hasPermission(user_id, 3)){
		msg = "관리자와 창고 담당 창고 관리자만 조회 할수있습니다";
		url = getContextPath+"/common/"+"dashboard.jsp";
		
	}
	
	//입고 하는 담당창고 인지 아닌지 확인후에  
	/*
	user_id 로 users 테이블과 storage_manager 테이블 join 해서
	storage_id 가 null 인경우 창고담당자여도 맡은 창고가 없는경우니까
	화면에 담당하는 창고가 없다고 표시
	StorageManagerBean = null 인경우겠네? 
	*/
	
	// 창고 관리자인 경우에만 담당 창고 조회
	else if(AuthCheck.hasPermission(user_id, 3)){
		
		sbean = sdao.getStorageManager(user_id);
		if(sbean == null){
			msg = "담당하는 창고가 없습니다";
			url = getContextPath+"/common/"+"dashboard.jsp";
		}
		
	}
	
    if(msg != null){
%>

    <script type="text/javascript">
        alert("<%=msg%>");
        location.href = "<%=url%>";
    </script>

<%
return;
    }
    
	
	//입고 상세 조회 및 상품·창고·수량 검수
	//관리자 조회 / 담당 창고 관리자 조회·검수
	// 관리자는 조회만 가능하고 / 해당 담당 창고 관리자는 조회 및 검수 까지 가능하다
	// 입고 대상의 상품·창고·수량을 검수하고, 담당 창고 관리자의 확정 요청을 처리한다.
	
	//조회
	// 조회를 할때 3개의 테이블을 join 해야함
	/*
	관리자 조회 / 창고 관리자 (담당)
	SHIPPED 발주 중 유효 배송이 DELIVERED이고 아직 입고되지 않은 대상을 조회한다.
	관련 테이블: purchase_orders, shipments, stock_io
	*/
	
	
	/*
	이게 조회
	1. purchase_orders 테이블: ORDER_STATUS가 'SHIPPED'인 건
	• 해당 데이터: PO_ID 4, 8, 9 (총 3건)
	2. shipments 테이블: 위 발주 중 SHIPMENT_STATUS가 'DELIVERED'인 건 (취소되지 않은 유효 배송)
	• PO_ID 4 → SHIPPING (제외)
	• PO_ID 8 → DELIVERED (포함)
	• PO_ID 9 → PROBLEM (제외)
	3. stock_io 테이블: 아직 입고(IO_TYPE = 'IN') 처리가 되지 않은 건
	• 현재 stock_io에는 PO_ID 5번만 입고 기록이 있으며, PO_ID 8번은 입고 기록이 없으므로 최종 조회 대상이 됩니다.
	
	*/

	/*
	1. 담당 창고 관리자 권한을 확인하고 발주 행을 잠근다. 발주 `SHIPPED`, 유효 배송 `DELIVERED`, 상품·창고·수량 일치, 미해결 문제와 중복 입고 여부를 다시 확인한다.
	2. `stock_io`에 `IN` 기록 추가 → `inventory` 수량 증가 → 발주 `RECEIVED` 변경을 **같은 `Connection`**으로 처리한다. 모두 성공하면 `commit()`, 실패하면 `rollback()`한다.
	3. 검수 불일치 시 입고를 보류하고 재고 변경을 막는다. 업무 문제·알림 저장은 민규의 역할 4 처리와 연결한다.
	4. 발주 8번으로 정상 입고를 확인하고 같은 발주를 재요청해 재고와 입고 이력이 추가로 반영되지 않는지 확인한다.
	*/
	
	//발주 번호를 이제 받으면 유효성 검사할거임
	// 발주 번호 유효성 검사
	long po_id = 0;

	try {
		po_id = Long.parseLong(request.getParameter("po_id"));

		if (po_id <= 0) {
			msg = "잘못된 발주 번호입니다";
			url = getContextPath + "/inventory/receiptList.jsp";
		}

	} catch (Exception e) {
		msg = "잘못된 발주 번호입니다";
		url = getContextPath + "/inventory/receiptList.jsp";
	}
	
	//입고 상세조회
	StockIODAO stockDao = StockIODAO.getInstance();
	
	ReceiptBean rb = null;
	
	//관리자인 경우 전체창고 의 입고 상세 조회 가능함
	if(AuthCheck.hasPermission(user_id, 1)){
		rb = stockDao.getReceiptDetail(po_id);
	}
	
	//담당 창고 관리자인 경우 담당 창고의 입고 상세 조회만 가능함
	else if(AuthCheck.hasPermission(user_id, 3)){
		//stockDao 안에 담당 창고 입고 상세 조회 만들어서 조회해야함 
		
		
	}
	
	//입고 상세조회 실패
	
	
%>
	
	
	
<%@ include file="/common/top.jsp" %>

receiptDetail.jsp<br>

<!-- 입고 상세정보 출력 -->

<table border="1">

</table>

<!-- 창고 관리자 전용 검수 입력 및 입고 확정 영역 -->

<%@ include file="/common/bottom.jsp" %>
