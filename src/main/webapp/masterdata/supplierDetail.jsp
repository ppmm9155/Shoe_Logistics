<%@ page import="common.SupplierUtil" %>
<%@page import="common.HtmlUtil"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="masterdata.bean.SupplierBean"%>
<%@page import="masterdata.dao.SupplierDAO"%>
<%@page import="common.AuthCheck"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
  
<%
    String msg = null;
    String url = null;

    // 로그인과 관리자 권한을 확인하고 안내할 화면을 정함
    String loginUserId = (String) session.getAttribute("user_id");
    if (loginUserId == null || loginUserId.isBlank()) {
        msg = "로그인이 필요합니다.";
        url = "../user/login.jsp";
    } else if (!AuthCheck.hasPermission(loginUserId, 1)) {
        msg = "관리자만 이용할 수 있습니다.";
        url = "../common/dashboard.jsp";
    }

    // 관리자 검사를 통과한 요청의 업체 번호만 확인
    long supply_id = 0;
    if (msg == null) {
        try {
            supply_id = Long.parseLong(request.getParameter("supply_id"));
        } catch (NumberFormatException e) {
            supply_id = 0;
        }

        if (supply_id <= 0 || supply_id > 9_999_999_999L) {
            msg = "공급업체 번호를 확인해 주세요.";
            url = "supplierList.jsp";
        }
    }

    SupplierBean sb = null;
    if (msg == null) {
        sb = SupplierDAO.getInstance().getSupplier(supply_id);
        if (sb == null) {
            msg = "공급업체 정보를 찾을 수 없습니다.";
            url = "supplierList.jsp";
        }
    }

    if (msg == null) {
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
%>
<%@ include file="/common/top.jsp" %>
<div class="detail-container">  
<script type="text/javascript">
	function terminate(){
		if(confirm("계약을 종료하시겠습니까?")){
			 document.myform.action="supplierTerminatePro.jsp";
	         document.myform.submit();
		}
	}
	
	function activate(){
		 if(confirm("계약을 다시 활성화하시겠습니까?")){
	            document.myform.action="supplierActivatePro.jsp";
	            document.myform.submit();
	        }
	}
</script>    

<h2>공급업체 상세정보</h2>
<section class="detail-section">
<form name="myform" method="post">
<input type="hidden" name="supply_id" value="<%=sb.getSupply_id()%>">
<table class="detail-table" border="1">
	    <tr>
            <th>공급업체 번호</th>
            <td><%=sb.getSupply_id()%></td>
        </tr>
        <tr>
            <th>공급업체명</th>
            <td><%=HtmlUtil.escape(SupplierUtil.label(sb.getSupply_name(), sb.getSupply_id()))%></td>
        </tr>
        <tr>
            <th>주소</th>
            <td><%=sb.getAddress()==null ? "미등록" : HtmlUtil.escape(sb.getAddress())%></td>
        </tr>
        <tr>
            <th>전화번호</th>
            <td><%=sb.getPhone()==null ? "미등록" : HtmlUtil.escape(sb.getPhone())%></td>
        </tr>
        <tr>
            <th>E-MAIL</th>
            <td><%=sb.getEmail()==null ? "미등록" : HtmlUtil.escape(sb.getEmail())%></td>
        </tr>
        <tr>
            <th>계약 시작일</th>
            <td><%=sb.getContract_start_at()==null ? "미등록" : sdf.format(sb.getContract_start_at())%></td>
        </tr>
        <tr>
            <th>계약 종료일</th>
            <td><%=sb.getContract_end_at()==null ? "미등록" : sdf.format(sb.getContract_end_at())%></td>
        </tr>
        <tr>
            <th>계약 상태</th>
            <td>
                <% if("ACTIVE".equals(sb.getStatus())){ %>
                    <span class="badge ok">계약 중</span>
                <% }else if("TERMINATED".equals(sb.getStatus())){ %>
                    <span class="badge no">계약 종료</span>
                <% }else{ %>
                    <span class="badge">미등록</span>
                <% } %>
            </td>
        </tr>
        
        </table>
<div class="detail-footer">
        		<input type="button" class="btn" value="정보수정" onclick="location.href='supplierUpdate.jsp?supply_id=<%=supply_id%>'">
        		<input type="button" class="btn line" value="거래 이력" onclick="location.href='../purchase/orderList.jsp?supply_id=<%=sb.getSupply_id()%>'">
        		  <% if(sb.getStatus().equals("ACTIVE")){ %>
                    <input type="button" class="btn danger" value="계약 종료" onclick="terminate()">
                <% }else{ %>
                    <input type="button" class="btn" value="계약 활성화" onclick="activate()">
                <% } %>
                <input type="button" class="btn line" value="목록" onclick="location.href='supplierList.jsp'">
        	</div>
</form>
</section>
</div>
<%@ include file="/common/bottom.jsp" %>
<% } else { %>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<% } %>
