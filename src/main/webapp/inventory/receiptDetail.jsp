<%@page import="user.bean.StorageManagerBean"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="common.AuthCheck"%>
<%@page import="inventory.bean.ReceiptBean"%>
<%@page import="inventory.dao.StockIODAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
	/*
	1. 담당 창고 관리자 권한을 확인하고 발주 행을 잠근다. 발주 `SHIPPED`, 유효 배송 `DELIVERED`, 상품·창고·수량 일치, 미해결 문제와 중복 입고 여부를 다시 확인한다.
	2. `stock_io`에 `IN` 기록 추가 → `inventory` 수량 증가 → 발주 `RECEIVED` 변경을 **같은 `Connection`**으로 처리한다. 모두 성공하면 `commit()`, 실패하면 `rollback()`한다.
	3. 검수 불일치 시 입고를 보류하고 재고 변경을 막는다. 업무 문제·알림 저장은 민규의 역할 4 처리와 연결한다.
	4. 발주 8번으로 정상 입고를 확인하고 같은 발주를 재요청해 재고와 입고 이력이 추가로 반영되지 않는지 확인한다.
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
	• 현재 stock_io에는 PO_ID 5번만 입고 기록이 있으며, PO_ID 8번은 입고 기록이 없으므로 최종 조회 대상이 됨
	
	*/
	
    StorageManagerDAO sdao = StorageManagerDAO.getInstance();
    StockIODAO stockDao = StockIODAO.getInstance();
	

  	//입고 하는 담당창고 인지 아닌지 확인후에  
  	/*
  	user_id 로 users 테이블과 storage_manager 테이블 join 해서
  	storage_id 가 null 인경우 창고담당자여도 맡은 창고가 없는경우니까
  	화면에 담당하는 창고가 없다고 표시
  	StorageManagerBean = null 인경우겠네? 
  	*/
    StorageManagerBean sbean = null;
    ReceiptBean rb = null;

    String user_id = (String) session.getAttribute("user_id");

    String getContextPath = request.getContextPath();

    String msg = null;
    String url = null;

    long po_id = 0;

    boolean isAdmin = false;
    boolean isStorageManager = false;

    // 로그인 여부 확인
    if(user_id == null || user_id.isBlank()){

        msg = "로그인이 필요합니다";
        url = getContextPath + "/user/login.jsp";

    }else{

        // 사용자 권한 검사
        isAdmin = AuthCheck.hasPermission(user_id, 1);
        isStorageManager = AuthCheck.hasPermission(user_id, 3);

        // 관리자 및 창고 관리자만 조회 가능
        if(!isAdmin && !isStorageManager){

            msg = "관리자와 창고 관리자만 조회할 수 있습니다";
            url = getContextPath + "/common/dashboard.jsp";

        }

        // 창고 관리자인 경우 담당 창고 조회
        else if(isStorageManager){

            sbean = sdao.getStorageManager(user_id);

            if(sbean == null || sbean.getStorage_id() <= 0){

                msg = "담당하는 창고가 없습니다";
                url = getContextPath + "/common/dashboard.jsp";

            }

        }

    }

    // 발주 번호 유효성 검사
    if(msg == null){

        try{

            po_id = Long.parseLong(request.getParameter("po_id"));

            if(po_id <= 0){

                msg = "잘못된 발주 번호입니다";
                url = getContextPath + "/inventory/receiptList.jsp";

            }

        }catch(Exception e){

            msg = "잘못된 발주 번호입니다";
            url = getContextPath + "/inventory/receiptList.jsp";

        }

    }

    // 입고 상세 조회
    if(msg == null){

        // 관리자는 전체 창고 입고 상세 조회 가능
        if(isAdmin){

            rb = stockDao.getReceiptDetail(po_id);

        }

        // 창고 관리자는 담당 창고 입고 상세 조회만 가능
        else if(isStorageManager){

            rb = stockDao.getReceiptDetailByStorage(
                    po_id, sbean.getStorage_id());

        }

        // 입고 상세 조회 실패
        if(rb == null){

            msg = "입고 가능한 발주가 아닙니다";
            url = getContextPath + "/inventory/receiptList.jsp";

        }

    }

    // 오류 메시지 및 화면 이동
    if(msg != null){

%>

    <script type="text/javascript">
        alert("<%=msg%>");
        location.href = "<%=url%>";
    </script>

<%

        return;

    }

    request.setAttribute("pageTitle", "입고 상세 조회");

%>

<%@ include file="/common/top.jsp" %>

<!-- 공통 유효성 검사 JS -->
<script src="<%=getContextPath%>/assets/js/validation.js"></script>

<script type="text/javascript">

    // 입고 검수 입력값 유효성 검사
    function receiptCheck(form){

        // 실제 상품 번호 검사
        if(!checkRequired(form.actual_product_id, "상품 번호")){
            return false;
        }

        if(!checkNumber(form.actual_product_id, "상품 번호")){
            return false;
        }

        if(!biggerThanZero(form.actual_product_id, "상품 번호")){
            return false;
        }

        // 실제 창고 번호 검사
        if(!checkRequired(form.actual_storage_id, "창고 번호")){
            return false;
        }

        if(!checkNumber(form.actual_storage_id, "창고 번호")){
            return false;
        }

        if(!biggerThanZero(form.actual_storage_id, "창고 번호")){
            return false;
        }

        // 실제 도착 수량 검사
        if(!checkRequired(form.actual_quantity, "입고 수량")){
            return false;
        }

        if(!checkNumber(form.actual_quantity, "입고 수량")){
            return false;
        }

        return confirm("입고 검수를 진행하시겠습니까?");

    }

</script>

<h2>입고 상세정보</h2>

<table border="1">

    <tr>
        <th>발주 번호</th>
        <td><%=rb.getPo_id()%></td>
    </tr>

    <tr>
        <th>상품 번호</th>
        <td><%=rb.getProduct_id()%></td>
    </tr>

    <tr>
        <th>상품명</th>
        <td><%=HtmlUtil.escape(rb.getProduct_name())%></td>
    </tr>

    <tr>
        <th>창고 번호</th>
        <td><%=rb.getStorage_id()%></td>
    </tr>

    <tr>
        <th>창고명</th>
        <td><%=HtmlUtil.escape(rb.getStorage_name())%></td>
    </tr>

    <tr>
        <th>발주 수량</th>
        <td><%=rb.getOrder_quantity()%></td>
    </tr>

    <tr>
        <th>발주 상태</th>
        <td><%=HtmlUtil.escape(rb.getOrder_status())%></td>
    </tr>

    <tr>
        <th>배송 번호</th>
        <td><%=rb.getShipment_id()%></td>
    </tr>

    <tr>
        <th>배송 상태</th>
        <td><%=HtmlUtil.escape(rb.getShipment_status())%></td>
    </tr>

    <tr>
        <th>운송장 번호</th>
        <td><%=HtmlUtil.escape(rb.getTracking_number())%></td>
    </tr>

    <tr>
        <th>배송 완료일</th>
        <td><%=rb.getDelivered_at()%></td>
    </tr>

</table>

<%
    // 담당 창고 관리자만 검수 및 입고 확정 가능
    if(isStorageManager){
%>

    <h2>입고 검수</h2>

    <form action="receiptConfirmPro.jsp"
          method="post"
          onsubmit="return receiptCheck(this)">

        <input type="hidden" name="po_id"
               value="<%=rb.getPo_id()%>">

        <table border="1">

            <tr>
                <th>실제 상품 번호</th>
                <td>
                    <input type="number"
                           name="actual_product_id"
                           min="1" step="1">
                </td>
            </tr>

            <tr>
                <th>실제 창고 번호</th>
                <td>
                    <input type="number"
                           name="actual_storage_id"
                           min="1" step="1">
                </td>
            </tr>

            <tr>
                <th>실제 도착 수량</th>
                <td>
                    <input type="number"
                           name="actual_quantity"
                           min="0" step="1">
                </td>
            </tr>

        </table>

        <input type="submit" value="입고 검수 및 확정">

    </form>

<%
    }
%>

<button type="button"
        onclick="location.href='receiptList.jsp'">
    목록
</button>

<%@ include file="/common/bottom.jsp" %>