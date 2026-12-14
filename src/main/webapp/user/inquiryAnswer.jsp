<%@page import="common.AuthCheck"%>
<%@page import="common.HtmlUtil"%>
<%@page import="user.bean.InquiryBean"%>
<%@page import="user.dao.InquiryDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    String msg = null;
    String url = null;
    String user_id = (String) session.getAttribute("user_id");

    // 관리자만 답변 가능
    if (user_id == null || user_id.isBlank()) {
        msg = "로그인이 필요합니다.";
        url = "login.jsp";
    } else if (!AuthCheck.hasPermission(user_id, 1)) {
        msg = "관리자만 답변할 수 있습니다.";
        url = "inquiryList.jsp";
    }

    // 문의 번호 확인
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

    // 문의 조회
    InquiryBean ibean = null;
    if (msg == null) {
        ibean = InquiryDAO.getInstance().selectByinquiryId(inquiry_id, user_id);
        if (ibean == null) {
            msg = "문의사항을 찾을 수 없습니다.";
            url = "inquiryList.jsp";
        }else if(!"PENDING".equals(ibean.getStatus()) && !"ANSWERED".equals(ibean.getStatus())){
            msg = "답변을 등록하거나 수정할 수 없는 문의사항입니다.";
            url = "inquiryDetail.jsp?inquiry_id=" + inquiry_id;
        }
    }

    if (msg != null) {
%>
<script>
    alert('<%= msg %>');
    location.href = '<%= url %>';
</script>
<%
        return;
    }

    // 기존 답변이 있는 경우 수정 모드
    boolean isEdit = "ANSWERED".equals(ibean.getStatus());
    String oldAnswer = ibean.getAnswer() == null ? "" : HtmlUtil.escape(ibean.getAnswer());

%>

<%@ include file="/common/top.jsp" %>

<script src="<%=request.getContextPath()%>/assets/js/validation.js"></script>

<script>
    function checkAnswer() {
        const form = document.AnswerInquiry;

        if (!checkRequired(form.answer, '답변 내용'))
            return false;

        return true;
    }
</script>

<h2>문의 내용</h2>

<table border="1">
    <tr>
        <th>문의사항 번호</th>
        <td><%= ibean.getInquiry_id() %></td>
    </tr>
    <tr>
        <th>문의사항 제목</th>
        <td><%= HtmlUtil.escape(ibean.getTitle()) %></td>
    </tr>
    <tr>
        <th>작성자</th>
        <td><%= HtmlUtil.escape(ibean.getName()) %> (<%= HtmlUtil.escape(ibean.getUser_id()) %>)</td>
    </tr>
    <tr>
        <th>작성일</th>
        <td><%= ibean.getCreated_at() %></td>
    </tr>
    <tr>
        <th>문의 내용</th>
        <td style="white-space: pre-wrap;"><%= HtmlUtil.escape(ibean.getContent()) %></td>
    </tr>
</table>

<br>

<h2><%=isEdit ? "답변 수정" : "답변 입력"%></h2>

<form name="AnswerInquiry" method="post" action="inquiryAnswerPro.jsp" onsubmit="return checkAnswer();">
    <input type="hidden" name="inquiry_id" value="<%= inquiry_id %>">

    <table border="1">
        <tr>
            <th>답변 관리자</th>
            <td><%= HtmlUtil.escape(user_id) %></td>
        </tr>
        <tr>
            <th>답변 내용</th>
            <td>
                <textarea name="answer" rows="8" cols="60" maxlength="<%= InquiryDAO.ANSWER_MAX_LENGTH %>"
                          placeholder="답변 내용을 입력하세요" required><%=oldAnswer%></textarea>
            </td>
        </tr>
        <tr>
            <td colspan="2" align="center">
                <input type="submit" class="btn" value="<%=isEdit ? "답변 수정" : "답변 등록"%>">
                <input type="button" class="btn line" value="취소"
                       onclick="location.href='inquiryDetail.jsp?inquiry_id=<%= inquiry_id %>'">
            </td>
        </tr>
    </table>
</form>

<%@ include file="/common/bottom.jsp" %>
