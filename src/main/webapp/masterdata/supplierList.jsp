<%@page import="common.HtmlUtil"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="masterdata.bean.SupplierBean"%>
<%@page import="java.util.ArrayList"%>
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

    if (msg == null) {

        SupplierDAO dao = SupplierDAO.getInstance();

        ArrayList<SupplierBean> lists = dao.getAllSupplier();

        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");

%>

<%@ include file="/common/top.jsp" %>

<h2 align="center">공급업체 목록</h2>

<h5 align="center">전체 공급업체 : <%=lists.size()%>개</h5>

<form name="myform" method="post" action="supplierTerminatePro.jsp">

    <table border="1" align="center" width="90%">

        <tr>
            <th>공급업체 번호</th>
            <th>공급업체명</th>
            <th>주소</th>
            <th>전화번호</th>
            <th>E-MAIL</th>
            <th>계약 시작일</th>
            <th>계약 종료일</th>
            <th>계약 상태</th>
        </tr>

        <% if(lists.size() == 0) { %>

            <tr>
                <td colspan="8" align="center">
                    등록된 공급업체가 없습니다.
                </td>
            </tr>

        <% } else {

            for(SupplierBean sb : lists) { %>

            <tr align="center">

                <td><%=sb.getSupply_id()%></td>

                <td>
                    <a href="supplierDetail.jsp?supply_id=<%=sb.getSupply_id()%>">
                        <%=HtmlUtil.escape(sb.getSupply_name())%>
                    </a>
                </td>

                <td><%=sb.getAddress() == null ? "미등록" : HtmlUtil.escape(sb.getAddress())%></td>

                <td><%=sb.getPhone() == null ? "미등록" : HtmlUtil.escape(sb.getPhone())%></td>

                <td><%=sb.getEmail() == null ? "미등록" : HtmlUtil.escape(sb.getEmail())%></td>

                <td><%=sb.getContract_start_at() == null ? "미등록" : sdf.format(sb.getContract_start_at())%></td>

                <td><%=sb.getContract_end_at() == null ? "미등록" : sdf.format(sb.getContract_end_at())%></td>

                <%-- 계약 상태 표시 --%>
                <td>
                    <% if("ACTIVE".equals(sb.getStatus())) { %>

                        계약 중

                    <% } else if("TERMINATED".equals(sb.getStatus())) { %>

                        계약 종료

                    <% } else { %>

                        미등록

                    <% } %>
                </td>

            </tr>

        <%
            }
        }
        %>

    </table>

    <input type="button" value="공급업체 등록"
        onclick="location.href='supplierForm.jsp'">

</form>

<%@ include file="/common/bottom.jsp" %>

<% } else { %>

<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>

<% } %>