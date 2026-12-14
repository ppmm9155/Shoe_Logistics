<%@page import="common.HtmlUtil"%>
<%@page import="masterdata.dao.SupplierDAO"%>
<%@page import="masterdata.bean.SupplierBean"%>
<%@page import="java.text.SimpleDateFormat"%>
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
<h2 align="center">공급업체 정보 수정</h2>
<form method="post" name="myform" action="supplierUpdatePro.jsp">
	  	<input type="hidden" name="supply_id" value="<%=sb.getSupply_id()%>">
	<table border="1" align="center" width="500">
		<tr>
			<td align="center">공급업체 번호</td>
			<td><%=sb.getSupply_id() %></td>
		</tr>
		<tr>
			<td align="center">공급업체명 <span class="required-mark" aria-hidden="true">*</span></td>
			<td><input type="text" name="supply_name" value="<%=HtmlUtil.escape(sb.getSupply_name())%>"></td>
		</tr>
		<tr>
			<td align="center">주소 <span class="required-mark" aria-hidden="true">*</span></td>
			<td><input type="text" name="address" value="<%=HtmlUtil.escape(sb.getAddress())%>"></td>
		</tr>
		<tr>
			<td align="center">전화번호 <span class="required-mark" aria-hidden="true">*</span></td>
			<td><input type="text" name="phone" value="<%=HtmlUtil.escape(sb.getPhone())%>"></td>
		</tr>
		<tr>
			<td align="center">E-MAIL</td>
			<td><input type="text" name="email" value="<%=HtmlUtil.escape(sb.getEmail())%>"></td>
		</tr>
		<tr>
			<td align="center">계약 시작일 <span class="required-mark" aria-hidden="true">*</span></td>
			<td><input type="date" name="contract_start_at"
                value="<%=sb.getContract_start_at()==null ? "" : sdf.format(sb.getContract_start_at())%>">
            </td>
		</tr>
		<tr>
			<td align="center">계약 종료일</td>
			<td><input type="date" name="contract_end_at"
			   		value="<%=sb.getContract_end_at()==null ? "" : sdf.format(sb.getContract_end_at())%>">
			</td>
		</tr>
		  <tr>
            <td align="center">계약 상태</td>
            <td>
    			<% if("ACTIVE".equals(sb.getStatus())){ %>
       			 	계약 중
    			<% }else if("TERMINATED".equals(sb.getStatus())){ %>
        			계약 종료
    			<% }else{ %>
        			미등록
    			<% } %>
</td>
        </tr>
        <tr>
        	<td colspan="2" align="center">
        		<input type="submit" class="btn" value="수정">
        		<input type="reset" class="btn line" value="초기화">
        	</td>
        </tr>
	</table>
</form>
<%@ include file="/common/bottom.jsp" %>
<% } else { %>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<% } %>
