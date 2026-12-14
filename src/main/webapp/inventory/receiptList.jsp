<%@page import="common.DateUtil"%>
<%@page import="common.OrderStatusUtil"%>
<%@page import="common.ShipmentStatusUtil"%>
<%@ page import="common.StorageUtil" %>
<%@page import="java.util.ArrayList"%>
<%@page import="user.bean.StorageManagerBean"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="common.AuthCheck"%>
<%@page import="common.Paging"%>
<%@page import="inventory.bean.ReceiptBean"%>
<%@page import="inventory.dao.StockIODAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%

    StorageManagerDAO sdao = StorageManagerDAO.getInstance();
    StockIODAO stockDao = StockIODAO.getInstance();

    StorageManagerBean sbean = null;

    ArrayList<ReceiptBean> lists = new ArrayList<ReceiptBean>();

    // 로그인 사용자 ID
    String user_id = (String) session.getAttribute("user_id");

    String getContextPath = request.getContextPath();

    String msg = null;
    String url = null;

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

    // 권한별 입고 대상 목록 조회
    int receiptCount = 0;
    if(msg == null){
        long storage_id = isAdmin ? 0 : sbean.getStorage_id();
        receiptCount = stockDao.getReceiptCount(storage_id);
        Paging receiptPaging = new Paging(request.getParameter("pageNum"), receiptCount);
        if(receiptCount >= 0){
            lists = stockDao.getReceipt(storage_id,
                receiptPaging.getStartRow(), receiptPaging.getEndRow());
        }
        if(receiptCount < 0 || lists == null){
            msg = "입고 대상 조회 중 오류가 발생했습니다";
            url = getContextPath + "/common/dashboard.jsp";
        }else{
            request.setAttribute("paging", receiptPaging);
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

    request.setAttribute("pageTitle", "입고 대상 목록");

%>

<%@ include file="/common/top.jsp" %>

<h2>입고 대상 목록</h2>

<p class="list-count">조회 결과 <strong><%=receiptCount%></strong>건</p>

<div class="list-table-wrap">
<table class="list-table">

    <tr>
        <th>발주 번호</th>
        <th>상품명</th>
        <th>창고명</th>
        <th class="num-cell">발주 수량 (켤레)</th>
        <th>발주 상태</th>
        <th>배송 상태</th>
        <th>운송장 번호</th>
        <th>배송 완료일</th>
        <th>상세 조회</th>
    </tr>

<%

    // 입고 대상이 없는 경우
    if(lists.size() == 0){

%>

    <tr>
        <td colspan="9">입고 대상이 없습니다</td>
    </tr>

<%

    }else{

        // 입고 대상 목록 출력
        for(ReceiptBean rb : lists){

%>

    <tr>

        <td><%=rb.getPo_id()%></td>

        <td><%=HtmlUtil.escape(rb.getProduct_name())%></td>

        <td><span class="<%=isAdmin ? "storage-label " + StorageUtil.colorClass(rb.getStorage_id()) : ""%>"><%=HtmlUtil.escape(StorageUtil.label(rb.getStorage_name(), rb.getStorage_id()))%></span></td>

        <td class="num-cell"><%=String.format("%,d", rb.getOrder_quantity())%></td>

        <td><%=HtmlUtil.escape(OrderStatusUtil.getStatusName(rb.getOrder_status()))%></td>

        <td><span class="badge <%= ShipmentStatusUtil.getStatusClass(rb.getShipment_status()) %>"><%=HtmlUtil.escape(ShipmentStatusUtil.getStatusName(rb.getShipment_status()))%></span></td>

        <td><%=HtmlUtil.escape(rb.getTracking_number())%></td>

        <td><%=DateUtil.dateTime(rb.getDelivered_at())%></td>

        <td>
            <a href="receiptDetail.jsp?po_id=<%=rb.getPo_id()%>">
                상세 조회
            </a>
        </td>

    </tr>

<%

        }//for

    }//else

%>

</table>
</div>

<jsp:include page="/common/paging.jsp" />
<%@ include file="/common/bottom.jsp" %>