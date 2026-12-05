<%@page import="common.AuthCheck"%>
<%@page import="common.HtmlUtil"%>
<%@page import="user.bean.InquiryBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="user.dao.InquiryDAO"%>

<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    // 세션에서 로그인 사용자 ID 가져오기
    String user_id = (String) session.getAttribute("user_id");

    // 로그인 여부 확인
    if(user_id == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    InquiryDAO idao = InquiryDAO.getInstance();

    ArrayList<InquiryBean> ilists = null;

    boolean isAdmin = false;

    // 관리자 : 전체 문의사항 조회
    if(AuthCheck.hasPermission(user_id, 1)) {

        ilists = idao.selectAll();
        isAdmin = true;

    }
    // 공급업체, 창고 관리자 : 본인 문의사항 조회
    else if(AuthCheck.hasPermission(user_id, 2)
         || AuthCheck.hasPermission(user_id, 3)) {

        ilists = idao.selectByUser_id(user_id);

    }
    // 접근 권한 없음
    else {
        response.sendError(403);
        return;
    }
%>

<h2>문의사항 목록 (전체글: <%=ilists.size()%>)</h2>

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

