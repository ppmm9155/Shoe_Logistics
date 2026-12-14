<%@ page import="common.StorageUtil" %>
<%@ page import="common.AuthCheck" %>
<%@ page import="common.HtmlUtil" %>
<%@ page import="masterdata.bean.StorageBean" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="masterdata.dao.StorageDAO" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    // 로그인 및 관리자 권한 확인
    String loginUserId = (String) session.getAttribute("user_id");

    if (loginUserId == null || loginUserId.isBlank()) {
        response.sendRedirect(request.getContextPath() + "/user/login.jsp");
        return;
    }

    if (!AuthCheck.hasPermission(loginUserId, 1)) {
        response.sendError(403);
        return;
    }

    // 검색 조건 받기
    String keyword = request.getParameter("keyword");
    String status = request.getParameter("status");

    if (keyword == null) {
        keyword = "";
    }

    if (status == null ||
        (!status.equals("Y") && !status.equals("N"))) {
        status = "";
    }

    StorageDAO storagedao = StorageDAO.getInstance();

    // 창고 번호 또는 창고 이름, 운영 상태 검색
    ArrayList<StorageBean> lists =
        storagedao.searchStorage(keyword, status);
%>

<%@ include file="/common/top.jsp" %>

<h2>창고 목록</h2>

<form method="get" action="storageList.jsp" class="toolbar">

    <input type="text" name="keyword"
        value="<%= HtmlUtil.escape(keyword) %>"
        placeholder="창고 번호 / 창고 이름 검색"
        style="width: 260px;">

    <select name="status">

        <option value=""
            <%= "".equals(status) ? "selected" : "" %>>
            전체 상태
        </option>

        <option value="Y"
            <%= "Y".equals(status) ? "selected" : "" %>>
            운영 중
        </option>

        <option value="N"
            <%= "N".equals(status) ? "selected" : "" %>>
            운영 중지
        </option>

    </select>

    <button type="submit" class="btn">검색</button>

    <a href="storageList.jsp" class="btn line">초기화</a>

    <a href="storageForm.jsp?mode=insert"
        class="btn toolbar-register">
        + 창고 등록
    </a>
</form>
<p class="list-count">조회 결과 <strong><%= lists.size() %></strong>개</p>

<div class="list-table-wrap">
<table class="list-table">

    <tr>
        <th>창고 번호</th>
        <th>창고 이름</th>
        <th>창고 주소</th>
        <th>창고 전화번호</th>
        <th>창고 상태</th>
    </tr>

    <% if (lists.size() == 0) { %>
        <tr>
            <td colspan="5" align="center">
                조회된 창고가 없습니다.
            </td>
        </tr>

    <% } else {
        for (StorageBean bean : lists) { %>

        <tr>

            <td>
                <%= bean.getStorage_id() %>
            </td>

            <td>
                <a href="storageDetail.jsp?storage_id=<%= bean.getStorage_id() %>">
                    <span class="storage-label <%=StorageUtil.colorClass(bean.getStorage_id())%>"><%=HtmlUtil.escape(StorageUtil.label(bean.getStorage_name(), bean.getStorage_id()))%></span>
                </a>
            </td>

            <td>
                <%= HtmlUtil.escape(bean.getAddress()) %>
            </td>

            <td>
                <%= bean.getPhone() == null
                    ? "미등록" : HtmlUtil.escape(bean.getPhone()) %>
            </td>

            <td>
                <span class="badge <%="Y".equals(bean.getStatus()) ? "ok" : "no"%>"><%="Y".equals(bean.getStatus()) ? "운영 중" : "운영 중지"%></span>
            </td>

        </tr>
    <%  }
    } %>
</table>
</div>
<%@ include file="/common/bottom.jsp" %>