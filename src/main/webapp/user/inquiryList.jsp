<%@page import="common.DateUtil"%>
<%@page import="common.RoleUtil"%>
<%@page import="common.AuthCheck"%>
<%@page import="common.Paging"%>
<%@page import="common.HtmlUtil"%>
<%@page import="user.bean.InquiryBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="user.dao.InquiryDAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    String msg = null;
    String url = null;
    String user_id = (String) session.getAttribute("user_id");
    ArrayList<InquiryBean> ilists = null;
    boolean isAdmin = false;

    // 관리자는 전체 문의, 공급업체와 창고 관리자는 본인 문의만 조회
    if (user_id == null || user_id.isBlank()) {
        msg = "로그인이 필요합니다.";
        url = "login.jsp";
    } else if (AuthCheck.hasPermission(user_id, 1)) {
        isAdmin = true;
    } else if (AuthCheck.hasPermission(user_id, 2) || AuthCheck.hasPermission(user_id, 3)) {
        // 본인 문의사항은 아래 목록 조회에서 확인
    } else {
        msg = "문의사항을 조회할 권한이 없습니다.";
        url = "../common/dashboard.jsp";
    }

    if (msg == null) {

        // 관리자 미답변 문의사항 조건 및 페이지 조회
        String filterStatus = request.getParameter("status");
        boolean pendingOnly = isAdmin && "PENDING".equals(filterStatus);
        InquiryDAO inquiryDao = InquiryDAO.getInstance();
        int inquiryCount = inquiryDao.getInquiryCount(user_id, pendingOnly);
        Paging inquiryPaging = new Paging(request.getParameter("pageNum"), inquiryCount);
        if(inquiryCount >= 0){
            ilists = inquiryDao.selectInquiryList(user_id, pendingOnly,
                inquiryPaging.getStartRow(), inquiryPaging.getEndRow());
        }
        boolean inquiryQueryError = ilists == null;
        if(inquiryQueryError){
            ilists = new ArrayList<InquiryBean>();
        }else{
            request.setAttribute("paging", inquiryPaging);
        }

    %>

<%@ include file="/common/top.jsp" %>
<h2>문의사항 목록</h2>

<% if(isAdmin){ %>

    <div class="toolbar">

        <a href="inquiryList.jsp" class="<%=!"PENDING".equals(filterStatus) ? "btn" : "btn line"%>">
            전체 문의
        </a>

        <a href="inquiryList.jsp?status=PENDING" class="<%="PENDING".equals(filterStatus) ? "btn" : "btn line"%>">
            미답변 문의
        </a>

    </div>

<% } %>

<%
    // 공급업체와 창고 관리자만 문의사항 등록 가능
    if(!isAdmin) {
%>
    <div class="toolbar">
        <a href="inquiryForm.jsp" class="btn toolbar-register">+ 문의사항 등록</a>
    </div>
<%
    }
%>

<p class="list-count">조회 결과 <strong><%=inquiryQueryError ? 0 : inquiryCount%></strong>건</p>
<div class="list-table-wrap">
<table class="list-table">

    <tr>
        <th>번호</th>
        <th>제목</th>
        <th>작성자</th>
        <th>작성자 권한</th>
        <th>상태</th>
        <th>작성일</th>
    </tr>

<%
    // 등록된 문의사항이 없는 경우
    if(ilists.size() == 0) {
%>
        <tr>
            <td colspan="6"><%=inquiryQueryError ? "문의사항 조회 중 오류가 발생했습니다." : "등록된 문의사항이 없습니다."%></td>
        </tr>
<%
    }

    for(InquiryBean ibean : ilists) {

        // 작성자의 권한을 명칭으로 변환
        String role = RoleUtil.roleName(ibean.getPermission());

        // 문의사항 상태를 한글로 변환
        String status = "";

        if("PENDING".equals(ibean.getStatus())) {
            status = "답변 대기";
        }
        else if("ANSWERED".equals(ibean.getStatus())) {
            status = "답변 완료";
        }
        else {
            status = "알 수 없음";
        }
%>

        <tr>
            <td><%=ibean.getInquiry_id()%></td>

            <td>
                <a href="inquiryDetail.jsp?inquiry_id=<%=ibean.getInquiry_id()%>">
                    <%=HtmlUtil.escape(ibean.getTitle())%>
                </a>
            </td>

            <td><%=HtmlUtil.escape(ibean.getName())%></td>
            <td><span class="<%=isAdmin ? "role-label " + RoleUtil.roleClass(ibean.getPermission()) : ""%>"><%=role%></span></td>
            <td><span class="badge <%="PENDING".equals(ibean.getStatus()) ? "wait" : ("ANSWERED".equals(ibean.getStatus()) ? "ok" : "")%>"><%=status%></span></td>
            <td><%=DateUtil.dateTime(ibean.getCreated_at())%></td>
        </tr>

<%
    }
%>

</table>
</div>
<jsp:include page="/common/paging.jsp" />
<%@ include file="/common/bottom.jsp" %>

<% } else { %>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<% } %>



