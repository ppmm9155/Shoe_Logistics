<%@page import="common.AuthCheck"%>
<%@page import="common.HtmlUtil"%>
<%@page import="user.bean.InquiryBean"%>
<%@page import="user.dao.InquiryDAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
// 로그인 사용자 ID 가져오기
    String user_id = (String) session.getAttribute("user_id");

    int inquiry_id = 0;

    // 문의사항 번호 유효성 검사
    try {
        // 문의사항 번호 가져오기
        inquiry_id = Integer.parseInt(request.getParameter("inquiry_id"));

        if(inquiry_id <= 0) {
            response.sendError(400);
            return;
        }

    } catch(NumberFormatException e) {
        response.sendError(400);
        return;
    }
    
	// 로그인 여부 확인
	if (user_id == null) {
		response.sendRedirect("login.jsp");
		return;
	}

	boolean isAdmin = false;

	// 관리자 권한 확인
	if (AuthCheck.hasPermission(user_id, 1)) {
		isAdmin = true;
	}
	// 공급업체, 창고 관리자 권한 확인
	else if (AuthCheck.hasPermission(user_id, 2) || AuthCheck.hasPermission(user_id, 3)) {
		isAdmin = false;
	}
	// 접근 권한 없음
	else {
		response.sendError(403);
		return;
	}
	
	InquiryDAO idao = InquiryDAO.getInstance();

	InquiryBean ibean = idao.selectByinquiryId(inquiry_id);

	// 문의사항이 존재하지 않는 경우
	if(ibean == null) {
	    response.sendError(404);
	    return;
	}
	
	// 관리자가 아닌 경우 본인 문의사항인지 확인
	if(!isAdmin) {
	    if(!user_id.equals(ibean.getUser_id())) {
	        response.sendError(403);
	        return;
	    }
	}
	
	// 작성자 권한 명칭 변환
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

	// 문의사항 상태 변환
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
<h2>문의사항 상세보기</h2>

<table border="1">
    <tr>
        <th>문의번호</th>
        <td><%=ibean.getInquiry_id()%></td>
    </tr>

    <tr>
        <th>제목</th>
        <td><%=HtmlUtil.escape(ibean.getTitle())%></td>
    </tr>

    <tr>
        <th>작성자</th>
        <td><%=HtmlUtil.escape(ibean.getName())%></td>
    </tr>

    <tr>
        <th>작성자 ID</th>
        <td><%=HtmlUtil.escape(ibean.getUser_id())%></td>
    </tr>

    <tr>
        <th>작성자 권한</th>
        <td><%=role%></td>
    </tr>

    <tr>
        <th>작성일</th>
        <td><%=ibean.getCreated_at()%></td>
    </tr>

    <tr>
        <th>상태</th>
        <td><%=status%></td>
    </tr>

    <tr>
        <th>문의 내용</th>
        <td style="white-space: pre-wrap;"><%=HtmlUtil.escape(ibean.getContent())%></td>
    </tr>
</table>

<br>

<input type="button" value="목록보기"
       onclick="location.href='inquiryList.jsp'">