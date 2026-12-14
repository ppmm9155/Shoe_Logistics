<%@page import="common.AuthCheck"%>
<%@page import="common.Paging"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="shipment.bean.ShipmentBean"%>
<%@page import="shipment.dao.ShipmentDAO"%>
<%@page import="common.HtmlUtil"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!-- 배송 목록 및 상태 검색 사용 권한 전체 (권한별 범위 제한) 범위는 한번에 할 것-->



<!-- create table shipments (
    shipment_id number(10) primary key,
    po_id number(10) not null
        references purchase_orders(po_id),
    carrier_id varchar2(100),
    tracking_number varchar2(100),
    shipment_status varchar2(20) default 'READY' not null
        check (shipment_status in
            ('READY', 'SHIPPING', 'DELIVERED', 'PROBLEM', 'CANCELLED')),
    registered_by varchar2(15) not null
        references users(user_id),
    created_at date default sysdate not null,
    shipped_at date,
    delivered_at date,
    last_checked_at date,
    api_status varchar2(100),
    cancelled_at date,
    unique (carrier_id, tracking_number)
); -->

<%
    request.setCharacterEncoding("UTF-8");

    String msg = null;
    String url = "../common/dashboard.jsp";
    String userId = (String) session.getAttribute("user_id");
    int permission = 0;
    boolean shippingOnly = "SHIPPING".equals(request.getParameter("status"));

    // 세션 아이디로 현재 계정의 권한을 확인
    if (userId == null || userId.isBlank()) {
        msg = "로그인이 필요합니다.";
        url = "../user/login.jsp";
    } else if (AuthCheck.hasPermission(userId, 1)) {
        permission = 1;
    } else if (AuthCheck.hasPermission(userId, 2)) {
        permission = 2;
    } else if (AuthCheck.hasPermission(userId, 3)) {
        permission = 3;
    } else {
        msg = "배송 조회 권한이 없습니다.";
    }

    if (msg == null) {
        ShipmentDAO shipdao = ShipmentDAO.getInstance();
        int shipmentCount = shipdao.getShipmentCount(0, userId, shippingOnly);
        Paging shipmentPaging = new Paging(request.getParameter("pageNum"), shipmentCount);
        ArrayList<ShipmentBean> lists = shipmentCount < 0 ? null :
            shipdao.selectShipmentHistory(0, userId, shippingOnly,
                shipmentPaging.getStartRow(), shipmentPaging.getEndRow());
        boolean shipmentQueryError = lists == null;
        if(shipmentQueryError){
            lists = new ArrayList<ShipmentBean>();
        }else{
            request.setAttribute("paging", shipmentPaging);
        }
        String shipmentTitle = shippingOnly ? "배송 중인 목록" : "배송 목록";
        request.setAttribute("pageTitle", shipmentTitle);
%>

<%@ include file="/common/top.jsp"%>

<%!
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");

    // 문자열: null이면 "-" / 아니면 escape
    String txt(String s) {
        return s == null ? "-" : HtmlUtil.escape(s);
    }

    // 날짜: null이면 "-"
    String date(java.sql.Timestamp t) {
        return t == null ? "-" : sdf.format(t);
    }

    // 배송 상태 한글 변환
    String statusName(String s) {
        if (s == null) return "-";
        switch (s) {
            case "READY":     return "출고 대기";
            case "SHIPPING":   return "배송 중";
            case "DELIVERED": return "배송 완료";
            case "PROBLEM":   return "배송 문제";
            case "CANCELLED": return "취소";
            default:          return HtmlUtil.escape(s);
        }
    }
%>

<script type = "text/javascript">
	function goInsertForm() {
		location.href = "shipmentForm.jsp";
	}
</script>

<h2><%=shipmentTitle%></h2>
<div class="toolbar">
    <a href="shipmentList.jsp" class="<%=!shippingOnly ? "btn" : "btn line"%>">전체 배송</a>
    <a href="shipmentList.jsp?status=SHIPPING" class="<%=shippingOnly ? "btn" : "btn line"%>">배송 중</a>
</div>
<p>전체 <%=shipmentQueryError ? 0 : shipmentCount%>건</p>

<form name="shipmentlist">
    <table border="1" align="center" width="90%">
        <tr>
            <th>배송 번호</th>
            <th>발주 번호</th>
            <th>택배사</th>
            <th>운송장 번호</th>
            <th>배송 상태</th>
            <th>등록자</th>
            <th>등록일</th>
            <th>출고일</th>
            <th>배송 완료일</th>
            <th>최근 조회일</th>
            <th>API 상태</th>
            <th>취소일</th>
        </tr>

        <% if (lists.isEmpty()) { %>
            <tr>
                <td colspan="12" align="center"><%=shipmentQueryError ? "배송 목록 조회 중 오류가 발생했습니다." : "등록된 배송 내역이 없습니다."%></td>
            </tr>
        <% } %>

        <% for (ShipmentBean sb : lists) { %>
            <tr align="center">
                <td><a href="shipmentDetail.jsp?shipment_id=<%=sb.getShipment_id()%>"><%=sb.getShipment_id()%></a></td>
                <td><%=sb.getPo_id()%></td>
                <td><%=txt(sb.getCarrier_id())%></td>
                <td><%=txt(sb.getTracking_number())%></td>
                <td><%=statusName(sb.getShipment_status())%></td>
                <td><%=txt(sb.getRegistered_by())%></td>
                <td><%=date(sb.getCreated_at())%></td>
                <td><%=date(sb.getShipped_at())%></td>
                <td><%=date(sb.getDelivered_at())%></td>
                <td><%=date(sb.getLast_checked_at())%></td>
                <td><%=txt(sb.getApi_status())%></td>
                <td><%=date(sb.getCancelled_at())%></td>
            </tr>
        <% } %>
        
    </table>
    
</form>

<% if (permission == 2) { %>
<input type = "button" value = "배송 및 재배송" onclick="return goInsertForm()">
<% } %>



<jsp:include page="/common/paging.jsp" />
<%@ include file="/common/bottom.jsp"%>
<% } else { %>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<% } %>
