<%@page import="common.AuthCheck"%>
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
        ilists = InquiryDAO.getInstance().selectAll();
        isAdmin = true;
    } else if (AuthCheck.hasPermission(user_id, 2) || AuthCheck.hasPermission(user_id, 3)) {
        ilists = InquiryDAO.getInstance().selectByUser_id(user_id);
    } else {
        msg = "문의사항을 조회할 권한이 없습니다.";
        url = "../common/dashboard.jsp";
    }

    if (msg == null) {

        // 문의사항 상태 검색
        String filterStatus = request.getParameter("status");

        if(ilists == null){
            ilists = new ArrayList<InquiryBean>();
        }

        // 관리자 미답변 문의사항 필터링
        if(isAdmin && "PENDING".equals(filterStatus)){

            ArrayList<InquiryBean> pendingLists = new ArrayList<>();

            for(InquiryBean ibean : ilists){

                if("PENDING".equals(ibean.getStatus())){
                    pendingLists.add(ibean);
                }
            }

            ilists = pendingLists;
        }

    %>

<%@ include file="/common/top.jsp" %>
<h2>문의사항 목록 (조회 건수: <%=ilists.size()%>)</h2>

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
    <table id="write">
        <tr>
            <th><a href="inquiryForm.jsp">글쓰기</a></th>
        </tr>
    </table>
<%
    }
%>

<table border="1">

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
            <td colspan="6">등록된 문의사항이 없습니다.</td>
        </tr>
<%
    }

    for(InquiryBean ibean : ilists) {

        // 작성자의 권한을 명칭으로 변환
        String role = "";

        switch(ibean.getPermission()) {
            case 1:
                role = "관리자";
                break;

            case 2:
                role = "공급업체";
                break;

            case 3:
                role = "창고 관리자";
                break;

            default:
                role = "알 수 없음";
        }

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
            <td><%=role%></td>
            <td><%=status%></td>
            <td><%=ibean.getCreated_at()%></td>
        </tr>

<%
    }
%>

</table>
<%@ include file="/common/bottom.jsp" %>

<% } else { %>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<% } %>



