<%@page import="common.DateUtil"%>
<%@page import="common.RoleUtil"%>
<%@page import="common.AuthCheck"%>
<%@page import="common.HtmlUtil"%>
<%@page import="user.bean.InquiryBean"%>
<%@page import="user.dao.InquiryDAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	
    String msg = null;
    String url = null;
    String user_id = (String) session.getAttribute("user_id");
    boolean isAdmin = false;

    // 문의를 조회하기 전에 로그인과 현재 권한을 확인
    if (user_id == null || user_id.isBlank()) {
        msg = "로그인이 필요합니다.";
        url = "login.jsp";
    } else {
        isAdmin = AuthCheck.hasPermission(user_id, 1);
        if (!isAdmin && !AuthCheck.hasPermission(user_id, 2) && !AuthCheck.hasPermission(user_id, 3)) {
            msg = "문의사항을 조회할 권한이 없습니다.";
            url = "../common/dashboard.jsp";
        }
    }

    // 잘못된 문의 번호는 DAO로 전달하지 않음
    long inquiry_id = 0;
    if (msg == null) {
        try {
            inquiry_id = Long.parseLong(request.getParameter("inquiry_id"));
        } catch (NumberFormatException e) {
            inquiry_id = 0;
        }
        if (inquiry_id <= 0 || inquiry_id > 9_999_999_999L) {
            msg = "문의사항 번호를 확인해 주세요.";
            url = "inquiryList.jsp";
        }
    }

    InquiryBean ibean = null;
    if (msg == null) {
        ibean = InquiryDAO.getInstance().selectByinquiryId(inquiry_id, user_id);

        // 관리자 외에는 본인이 작성한 문의만 볼 수 있음
        if (ibean == null) {
            msg = "문의사항을 찾을 수 없거나 조회 권한이 없습니다.";
            url = "inquiryList.jsp";
        }
    }

    if (msg == null) {
	// 작성자 권한 명칭 변환
	String role = RoleUtil.roleName(ibean.getPermission());
	
	//답변 테이블을 만들기 위한 사전 준비
	String AnswerTime = DateUtil.dateTime(ibean.getAnswered_at());
	if(ibean.getAnswer() == null) {
		ibean.setAnswer("관리자가 대답하지 않았습니다");
		ibean.setAnswered_by("답변이 등록되지 않았습니다");
		AnswerTime = "-";
		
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



<%@ include file="/common/top.jsp" %>
<div class="detail-container">
<h2>문의사항 상세보기</h2>

<section class="detail-section">
<table class="detail-table" border="1">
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
        <td><span class="<%=isAdmin ? "role-label " + RoleUtil.roleClass(ibean.getPermission()) : ""%>"><%=role%></span></td>
    </tr>

    <tr>
        <th>작성일</th>
        <td><%=DateUtil.dateTime(ibean.getCreated_at())%></td>
    </tr>

    <tr>
        <th>상태</th>
        <td><span class="badge <%="PENDING".equals(ibean.getStatus()) ? "wait" : ("ANSWERED".equals(ibean.getStatus()) ? "ok" : "")%>"><%=status%></span></td>
    </tr>

    <tr>
        <th>문의 내용</th>
        <td style="white-space: pre-wrap;"><%=HtmlUtil.escape(ibean.getContent())%></td>
    </tr>
</table>
</section>
<section class="detail-section">
<h3>답변</h3>
<table class="detail-table" border="1">
	<tr>
		<th>답변한 관리자 ID</th>
		<td><%=HtmlUtil.escape(ibean.getAnswered_by())%></td>
	</tr>

	<tr>
		<th>답변 내용</th>
		<td style="white-space: pre-wrap;"><%=HtmlUtil.escape(ibean.getAnswer())%></td>
	</tr>

	<tr>
		<th>답변한 시간</th>
		<td><%=AnswerTime %></td>
	</tr>
</table>
</section>
<div class="detail-footer">
<input type="button" class="btn line" value="목록보기"
       onclick="location.href='inquiryList.jsp'">
       
<% if(isAdmin && ("PENDING".equals(ibean.getStatus()) || "ANSWERED".equals(ibean.getStatus()))){ %>
    <input type="button" class="btn"
           value="<%="ANSWERED".equals(ibean.getStatus()) ? "답변 수정하기" : "문의 답변하기"%>"
           onclick="location.href='inquiryAnswer.jsp?inquiry_id=<%= inquiry_id %>'">
<% } %>
</div>
</div>
<%@ include file="/common/bottom.jsp" %>
<% } else { %>
<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<% } %>
