<%@page import="common.DateUtil"%>
<%@ page import="common.StorageUtil" %>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="user.bean.StorageManagerBean"%>
<%@page import="common.AuthCheck"%>
<%@page import="inventory.bean.InventoryBean"%>
<%@page import="inventory.dao.InventoryDAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%

    //로그인 사용자
    String user_id = (String) session.getAttribute("user_id");

    String getContextPath = request.getContextPath();

    String msg = null;
    String url = null;

    //권한 검사용
    boolean isAdmin = false;
    boolean isStorageManager = false;

    InventoryDAO idao = InventoryDAO.getInstance();
    StorageManagerDAO smdao = StorageManagerDAO.getInstance();

    StorageManagerBean sbean = null;
    InventoryBean ib = null;

    // 재고 상세 조회 파라미터
    long storage_id = 0;
    long product_id = 0;

    // 로그인 확인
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

        // 창고 관리자의 담당 창고 조회
        else if(isStorageManager){

            sbean = smdao.getStorageManager(user_id);

            if(sbean == null || sbean.getStorage_id() <= 0){

                msg = "담당하는 창고가 없습니다";
                url = getContextPath + "/common/dashboard.jsp";

            }

        }

    }// 로그인 및 권한검사

    //파라미터 유효성 검사
    if(msg == null){

        try{

            storage_id = Long.parseLong(request.getParameter("storage_id"));

            product_id = Long.parseLong(request.getParameter("product_id"));

            if(storage_id <= 0 || product_id <= 0){
                msg = "잘못된 재고 조회 정보입니다";
                url = getContextPath + "/inventory/inventoryList.jsp";

            }

        }catch(Exception e){
            msg = "잘못된 재고 조회 정보입니다";
            url = getContextPath + "/inventory/inventoryList.jsp";

        }

    }

    // 창고 관리자의 담당 창고 일치 여부 검사
    if(msg == null && isStorageManager){

        if(sbean.getStorage_id() != storage_id){
            msg = "담당 창고의 재고만 조회할 수 있습니다";
            url = getContextPath + "/inventory/inventoryList.jsp";

        }

    }

    // 재고 상세 조회
    if(msg == null){

        ib = idao.getInventoryDetail(storage_id, product_id);

        // 조회된 재고가 없는 경우
        if(ib == null){

            msg = "조회할 수 없는 재고 정보입니다";
            url = getContextPath + "/inventory/inventoryList.jsp";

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

    // 부족 재고 여부
    boolean lowStock = ib.getQuantity() < ib.getSafety_stock();

    request.setAttribute("pageTitle", "재고 상세정보");

%>

<%@ include file="/common/top.jsp" %>
<div class="detail-container">

<!-- 공통 유효성 검사 JS -->
<script src="<%=getContextPath%>/assets/js/validation.js"></script>

<script type="text/javascript">

    // 안전 재고 입력값 유효성 검사
    function safetyStockCheck(form){

        if(!checkRequired(form.safety_stock, "안전 재고")){
            return false;
        }

        if(!checkNumber(form.safety_stock, "안전 재고")){
            return false;
        }

        if(!checkMaxLength(form.safety_stock, "안전 재고", 10)){
            return false;
        }

        return confirm("안전 재고 기준을 변경하시겠습니까?");

    }

</script>

<h2>재고 상세정보</h2>

<section class="detail-section">
<table class="detail-table" border="1">

    <tr>
        <th>창고 번호</th>
        <td><%=ib.getStorage_id()%></td>
    </tr>

    <tr>
        <th>창고명</th>
        <td><span class="<%=isAdmin ? "storage-label " + StorageUtil.colorClass(ib.getStorage_id()) : ""%>"><%=HtmlUtil.escape(StorageUtil.label(ib.getStorage_name(), ib.getStorage_id()))%></span></td>
    </tr>

    <tr>
        <th>상품 번호</th>
        <td><%=ib.getProduct_id()%></td>
    </tr>

    <tr>
        <th>상품명</th>
        <td><%=HtmlUtil.escape(ib.getProduct_name())%></td>
    </tr>

    <tr>
        <th>현재 재고</th>
        <td><%=String.format("%,d", ib.getQuantity())%>켤레</td>
    </tr>

    <tr>
        <th>안전 재고</th>
        <td><%=String.format("%,d", ib.getSafety_stock())%>켤레</td>
    </tr>

    <tr>
        <th>재고 상태</th>
        <td>

<span class="badge <%=lowStock ? "no" : "ok"%>"><%=lowStock ? "부족" : "정상"%></span>

        </td>
    </tr>

    <tr>
        <th>갱신 일시</th>
        <td><%=DateUtil.dateTime(ib.getUpdated_at())%></td>
    </tr>

</table>
</section>

<%

    // 담당 창고 관리자만 안전 재고 변경 가능
    if(isStorageManager){

%>

    <h3 class="action-section">안전 재고 기준 변경</h3>

    <form class="action-form" action="safetyStockPro.jsp"
          method="post"
          onsubmit="return safetyStockCheck(this)">

        <input type="hidden" name="storage_id"
               value="<%=ib.getStorage_id()%>">

        <input type="hidden" name="product_id"
               value="<%=ib.getProduct_id()%>">

        <table class="detail-table" border="1">

            <tr>
                <th>안전 재고</th>

                <td>
                    <input type="text"
                           name="safety_stock"
                           maxlength="10"
                           value="<%=ib.getSafety_stock()%>">
                </td>
            </tr>

        </table>

        <div class="action-buttons"><input type="submit" class="btn" value="안전 재고 변경"></div>

    </form>

<%

    }

%>

<button type="button" class="btn line"
        onclick="location.href='inventoryList.jsp'">
    목록
</button>

</div>
<%@ include file="/common/bottom.jsp" %>