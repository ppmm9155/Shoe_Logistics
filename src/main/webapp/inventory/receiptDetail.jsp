<%@page import="common.DateUtil"%>
<%@page import="common.OrderStatusUtil"%>
<%@page import="common.ShipmentStatusUtil"%>
<%@ page import="common.StorageUtil" %>
<%@page import="user.bean.StorageManagerBean"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="common.AuthCheck"%>
<%@page import="inventory.bean.ReceiptBean"%>
<%@page import="inventory.dao.StockIODAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    /*
    1. 담당 창고 관리자 권한을 확인하고 발주 행을 잠근다.
    2. 발주 SHIPPED, 유효 배송 DELIVERED, 상품·창고·수량 일치,
       미해결 문제와 중복 입고 여부를 확인한다.
    3. 검수 불일치 시 입력값 수정 및 재검수 기회를 제공한다.
    4. 실제 검수 불일치 확정 시 업무 문제 및 알림을 등록한다.
    5. 정상 입고 시 stock_io IN 기록 추가,
       inventory 수량 증가, 발주 RECEIVED 변경을
       같은 Connection에서 처리한다.
    */

    StorageManagerDAO sdao = StorageManagerDAO.getInstance();
    StockIODAO stockDao = StockIODAO.getInstance();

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

            po_id = Long.parseLong(
                    request.getParameter("po_id"));

            if(po_id <= 0){

                msg = "잘못된 발주 번호입니다";
                url = getContextPath
                        + "/inventory/receiptList.jsp";

            }

        }catch(Exception e){

            msg = "잘못된 발주 번호입니다";
            url = getContextPath
                    + "/inventory/receiptList.jsp";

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
            url = getContextPath
                    + "/inventory/receiptList.jsp";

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


    // 검수 불일치 결과 및 이전 입력값
    boolean mismatchPreview = false;

    long previewProductId = 0;
    long previewStorageId = 0;
    long previewQuantity = 0;


    // 창고 관리자의 검수 불일치 결과 확인
    if(isStorageManager){

        mismatchPreview = Boolean.TRUE.equals(
                request.getAttribute("mismatchPreview"));

        // receiptConfirmPro.jsp에서 전달한 값
        if(mismatchPreview){

            previewProductId = (Long)
                    request.getAttribute("previewProductId");

            previewStorageId = (Long)
                    request.getAttribute("previewStorageId");

            previewQuantity = (Long)
                    request.getAttribute("previewQuantity");

        }

    }


    request.setAttribute("pageTitle", "입고 상세 조회");

%>

<%@ include file="/common/top.jsp" %>
<div class="detail-container">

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

        if(Number(form.actual_quantity.value) < 0){

            alert("입고 수량은 0 이상이어야 합니다");
            form.actual_quantity.focus();

            return false;

        }

        if(Number(form.actual_quantity.value) > 9999999999){

            alert("입고 수량이 허용 범위를 초과했습니다");
            form.actual_quantity.focus();

            return false;

        }

        return confirm("입고 검수를 진행하시겠습니까?");

    }


    // 실제 검수 불일치 문제 등록 확인
    function mismatchCheck(){

        return confirm(
            "실제 검수 불일치를 업무 문제로 등록하시겠습니까?\n"
            + "등록 이후에는 관리자가 문제를 해결해야 입고할 수 있습니다."
        );

    }

</script>


<h2>입고 상세정보</h2>

<section class="detail-section">
<table class="detail-table" border="1">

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
        <td><span class="<%=isAdmin ? "storage-label " + StorageUtil.colorClass(rb.getStorage_id()) : ""%>"><%=HtmlUtil.escape(StorageUtil.label(rb.getStorage_name(), rb.getStorage_id()))%></span></td>
    </tr>

    <tr>
        <th>발주 수량</th>
        <td><%=String.format("%,d", rb.getOrder_quantity())%>켤레</td>
    </tr>

    <tr>
        <th>발주 상태</th>
        <td><%=HtmlUtil.escape(OrderStatusUtil.getStatusName(rb.getOrder_status()))%></td>
    </tr>

    <tr>
        <th>배송 번호</th>
        <td><%=rb.getShipment_id()%></td>
    </tr>

    <tr>
        <th>배송 상태</th>
        <td><span class="badge <%= ShipmentStatusUtil.getStatusClass(rb.getShipment_status()) %>"><%=HtmlUtil.escape(ShipmentStatusUtil.getStatusName(rb.getShipment_status()))%></span></td>
    </tr>

    <tr>
        <th>운송장 번호</th>
        <td><%=HtmlUtil.escape(rb.getTracking_number())%></td>
    </tr>

    <tr>
        <th>배송 완료일</th>
        <td><%=DateUtil.dateTime(rb.getDelivered_at())%></td>
    </tr>

</table>
</section>


<%
    // 담당 창고 관리자만 검수 및 입고 확정 가능
    if(isStorageManager){

        // 검수 불일치가 발생한 경우
        if(mismatchPreview){
%>

    <section class="detail-section">
<h3 style="color:#c0392b;">검수 불일치 발견</h3>

    <p>
        발주 정보와 실제 입력한 검수 정보가 일치하지 않습니다.
    </p>

    <p>
        입력 실수인 경우 값을 수정하고 다시 검수해 주세요.
        실제 검수 불일치인 경우 업무 문제를 등록해 주세요.
    </p>

    <table class="detail-history" border="1">

        <tr>
            <th>검수 항목</th>
            <th>발주 정보</th>
            <th>실제 입력값</th>
            <th>검수 결과</th>
        </tr>

        <!-- 상품 번호 비교 -->
        <tr>

            <td>상품 번호</td>

            <td><%=rb.getProduct_id()%></td>

            <td><%=previewProductId%></td>

            <td>

                <% if(rb.getProduct_id() == previewProductId){ %>

                    <span class="badge ok">일치</span>

                <% }else{ %>

                    <span class="badge no">불일치</span>

                <% } %>

            </td>

        </tr>


        <!-- 창고 번호 비교 -->
        <tr>

            <td>창고 번호</td>

            <td><%=rb.getStorage_id()%></td>

            <td><%=previewStorageId%></td>

            <td>

                <% if(rb.getStorage_id() == previewStorageId){ %>

                    <span class="badge ok">일치</span>

                <% }else{ %>

                    <span class="badge no">불일치</span>

                <% } %>

            </td>

        </tr>


        <!-- 수량 비교 -->
        <tr>

            <td>수량</td>

            <td><%=String.format("%,d", rb.getOrder_quantity())%>켤레</td>

            <td><%=String.format("%,d", previewQuantity)%>켤레</td>

            <td>

                <% if(rb.getOrder_quantity() == previewQuantity){ %>

                    <span class="badge ok">일치</span>

                <% }else{ %>

                    <span class="badge no">불일치</span>

                <% } %>

            </td>

        </tr>

    </table>


    <!-- 실제 검수 불일치 업무 문제 등록 -->
    <form class="action-form" action="receiptConfirmPro.jsp"
          method="post"
          onsubmit="return mismatchCheck()">

        <!-- 실제 불일치 등록 요청 -->
        <input type="hidden"
               name="action"
               value="reportMismatch">

        <input type="hidden"
               name="po_id"
               value="<%=rb.getPo_id()%>">

        <input type="hidden"
               name="actual_product_id"
               value="<%=previewProductId%>">

        <input type="hidden"
               name="actual_storage_id"
               value="<%=previewStorageId%>">

        <input type="hidden"
               name="actual_quantity"
               value="<%=previewQuantity%>">

        <div class="action-buttons"><input type="submit" class="btn danger"
               value="실제 불일치 확정 및 문제 등록"></div>

    </form>

    <p>
        위 버튼은 비교표에 표시된 검수 결과를 업무 문제로 등록합니다.
    </p>
</section>

<%
        }// 검수 불일치 안내 종료
%>


    <h3 class="action-section">입고 검수</h3>

    <form class="action-form" action="receiptConfirmPro.jsp"
          method="post"
          onsubmit="return receiptCheck(this)">

        <!-- 일반 검수 및 입고 확정 요청 -->
        <input type="hidden"
               name="action"
               value="check">

        <input type="hidden"
               name="po_id"
               value="<%=rb.getPo_id()%>">

        <table class="detail-table" border="1">

            <tr>

                <th>실제 상품 번호</th>

                <td>

                    <input type="number"
                           name="actual_product_id"
                           min="1"
                           step="1"
                           value="<%=mismatchPreview
                               ? String.valueOf(previewProductId)
                               : ""%>">

                </td>

            </tr>


            <tr>

                <th>실제 창고 번호</th>

                <td>

                    <input type="number"
                           name="actual_storage_id"
                           min="1"
                           step="1"
                           value="<%=mismatchPreview
                               ? String.valueOf(previewStorageId)
                               : ""%>">

                </td>

            </tr>


            <tr>

                <th>실제 도착 수량</th>

                <td>

                    <input type="number"
                           name="actual_quantity"
                           min="0"
                           max="9999999999"
                           step="1"
                           value="<%=mismatchPreview
                               ? String.valueOf(previewQuantity)
                               : ""%>">

                </td>

            </tr>

        </table>


        <div class="action-buttons"><input type="submit" class="btn"
               value="<%=mismatchPreview
                   ? "재검수 및 입고 확정"
                   : "입고 검수 및 확정"%>"></div>

    </form>

<%
    }// 창고 관리자 검수 영역 종료
%>


<button type="button" class="btn line"
        onclick="location.href='receiptList.jsp'">
    목록
</button>

</div>
<%@ include file="/common/bottom.jsp" %>