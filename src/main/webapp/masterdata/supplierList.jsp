<%@ page import="common.SupplierUtil" %>
<%@ page import="common.HtmlUtil" %>
<%@ page import="common.Paging" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="masterdata.bean.SupplierBean" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="masterdata.dao.SupplierDAO" %>
<%@ page import="common.AuthCheck" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    String keyword = request.getParameter("keyword");
    String contractStatus = request.getParameter("contractStatus");

    // 기존 팀원 코드의 status 파라미터도 받을 수 있도록 처리
    if (contractStatus == null) {
        contractStatus = request.getParameter("status");
    }

    if (keyword == null) {
        keyword = "";
    }

    if (contractStatus == null ||
        (!contractStatus.equals("ACTIVE") &&
         !contractStatus.equals("TERMINATED"))) {
        contractStatus = "";
    }

    String msg = null;
    String url = null;

    // 로그인과 관리자 권한 확인
    String loginUserId = (String) session.getAttribute("user_id");

    if (loginUserId == null || loginUserId.isBlank()) {
        msg = "로그인이 필요합니다.";
        url = "../user/login.jsp";

    } else if (!AuthCheck.hasPermission(loginUserId, 1)) {
        msg = "관리자만 이용할 수 있습니다.";
        url = "../common/dashboard.jsp";
    }

    // 계약 만료 업체 자동 종료 처리
    if (msg == null) {
        int syncCnt = SupplierDAO.getInstance()
                                 .syncExpiredSuppliers(loginUserId);

        if (syncCnt < 0) {
            msg = "공급업체 계약 상태 자동 갱신에 실패했습니다.";
            url = "../common/dashboard.jsp";
        }
    }

    if (msg == null) {

        SupplierDAO dao = SupplierDAO.getInstance();

        // 공급업체 검색 결과 전체 건수
        int count = dao.getSupplierCount(keyword, contractStatus);

        // 공통 페이징
        Paging supplierPaging = new Paging(
            request.getParameter("pageNum"), count
        );

        // 공급업체 페이지별 조회
        ArrayList<SupplierBean> lists = count < 0 ? null :
            dao.getSupplierList(
                keyword,
                contractStatus,
                supplierPaging.getStartRow(),
                supplierPaging.getEndRow()
            );

        // 조회 결과 확인
        boolean queryError = lists == null;

        if(queryError){
            lists = new ArrayList<SupplierBean>();
        }else{
            request.setAttribute("paging", supplierPaging);
        }

        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");

        request.setAttribute("pageTitle", "공급업체 목록");
%>

<%@ include file="/common/top.jsp" %>

<h2>공급업체 목록</h2>

<!-- 공급업체 검색 -->
<form method="get" action="supplierList.jsp" class="toolbar">

    <input type="text" name="keyword"
        value="<%= HtmlUtil.escape(keyword) %>"
        placeholder="공급업체 번호 / 업체명 검색"
        style="width: 260px;">

    <select name="contractStatus">

        <option value=""
            <%= "".equals(contractStatus) ? "selected" : "" %>>
            전체 계약 상태
        </option>

        <option value="ACTIVE"
            <%= "ACTIVE".equals(contractStatus) ? "selected" : "" %>>
            계약 중
        </option>

        <option value="TERMINATED"
            <%= "TERMINATED".equals(contractStatus) ? "selected" : "" %>>
            계약 종료
        </option>

    </select>

    <button type="submit" class="btn">검색</button>

    <a href="supplierList.jsp" class="btn line">초기화</a>

    <a href="supplierForm.jsp" class="btn toolbar-register">
        + 공급업체 등록
    </a>

</form>

<p class="list-count">조회 결과 <strong><%=queryError ? 0 : count%></strong>개</p>

<div class="list-table-wrap">
<table class="list-table">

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

    <% if (lists.size() == 0) { %>

        <tr>
            <td colspan="8" align="center">
                <%=queryError
                    ? "공급업체 조회 중 오류가 발생했습니다."
                    : "조회된 공급업체가 없습니다."%>
            </td>
        </tr>

    <% } else {

        for (SupplierBean sb : lists) { %>

        <tr>

            <td>
                <%= sb.getSupply_id() %>
            </td>

            <td>
                <a href="supplierDetail.jsp?supply_id=<%= sb.getSupply_id() %>">
                    <span class="supplier-label <%=SupplierUtil.colorClass(sb.getSupply_id())%>"><%=HtmlUtil.escape(SupplierUtil.label(sb.getSupply_name(), sb.getSupply_id()))%></span>
                </a>
            </td>

            <td>
                <%= sb.getAddress() == null
                    ? "미등록" : HtmlUtil.escape(sb.getAddress()) %>
            </td>

            <td>
                <%= sb.getPhone() == null
                    ? "미등록" : HtmlUtil.escape(sb.getPhone()) %>
            </td>

            <td>
                <%= sb.getEmail() == null
                    ? "미등록" : HtmlUtil.escape(sb.getEmail()) %>
            </td>

            <td>
                <%= sb.getContract_start_at() == null
                    ? "미등록" : sdf.format(sb.getContract_start_at()) %>
            </td>

            <td>
                <%= sb.getContract_end_at() == null
                    ? "미등록" : sdf.format(sb.getContract_end_at()) %>
            </td>

            <td>

                <% if ("ACTIVE".equals(sb.getStatus())) { %>

                    <span class="badge ok">계약 중</span>

                <% } else if ("TERMINATED".equals(sb.getStatus())) { %>

                    <span class="badge no">계약 종료</span>

                <% } else { %>

                    <span class="badge">미등록</span>

                <% } %>

            </td>

        </tr>

    <%  }
    } %>

</table>
</div>

<!-- 공통 페이징 -->
<jsp:include page="/common/paging.jsp" />

<%@ include file="/common/bottom.jsp" %>

<% } else { %>

<script type="text/javascript">
    alert("<%= msg %>");
    location.href = "<%= url %>";
</script>

<% } %>