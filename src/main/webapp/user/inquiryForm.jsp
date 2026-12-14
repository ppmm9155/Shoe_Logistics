<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="common.AuthCheck"%>
<%@ page import="common.HtmlUtil"%>
<%-- 
inquiryForm 등록성공시 그리고 inquiryForm 등록 실패시

문의사항을 등록을 할려면 관리자가 아닌 공급업체와 창고관리자만 등록을 할수있어야함
관리자인 경우는 등록자체를 못함 아예 안보이게

문의사항 등록할떄도 유효성검사 즉 문의사항 제목 과 문의내용이 빈값인지 권한이 2,3인지 (관리자가 아닌지) 확인후에 
등록
이래도 실패하면 ==> 다시 문의사항 등록 화면으로 이동
등록 성공하면 ==> 문의사항 리스트로 이동 (inquiryList.jsp)

등록성공 이후 ==> 문의사항 리스트로 갈때에도 권한 을 확인후에 관리자는 전체조회 (에초에 등록할때 관리자는 등록못하지만)
공급 업체와 창고 관리자는 본인(자기자신)의 문의사항만 목록으로 볼수있게함 

지금 문제는 관리자 로그인이후 ==> 관리자인데 문의사항을 등록가능하다는것 

 --%> 
<%
    String user_id = (String) session.getAttribute("user_id");
	
	String msg = null;
	String url = null;
	
	//로그인 여부 확인
	if(user_id == null || user_id.isBlank()){
		msg = "로그인이 필요합니다";
		url ="login.jsp";
	}
	
	// 공급업체와 창고 관리자만 등록 가능 
	//2와3이 아닌경우 에러 2또는 3이면 가능
	else if(!AuthCheck.hasPermission(user_id, 2)
			&& !AuthCheck.hasPermission(user_id,3)){
		
		msg = "공급업체와 창고 관리자만 문의사항을 등록할 수 있습니다.";
	    url = "inquiryList.jsp";
		
	}
	
    // 제목표시하는거
    if(msg == null){
    	request.setAttribute("pageTitle", "문의사항 등록");
    
    
    
%>


<%@ include file="/common/top.jsp" %>
<script src="<%=request.getContextPath()%>/assets/js/validation.js"></script>
<script>
function checkInquiry(form) {
    if (!checkRequired(form.title, "문의 사항 제목")) return false;
    if (!checkMaxLength(form.title, "문의 사항 제목", 100)) return false;
    if (!checkRequired(form.content, "문의 내용")) return false;
    if (!checkMaxLength(form.content, "문의 내용", 1000)) return false;
    return true;
}
</script>
<h2>문의사항 등록</h2>
<form name="sub_Inquiry" method="post" action="inquiryPro.jsp" novalidate onsubmit="return checkInquiry(this);">
<table border = "1">
	<tr>
		<td>작성자 id</td>
		<td><%= HtmlUtil.escape(user_id) %></td>	
	</tr>
	<!-- 아마 여기 부분은 로그인 부분 만들면 수정해야할 것 같습니다 -->
	<tr>
		<td>문의 사항 제목 <span class="required-mark" aria-hidden="true">*</span></td>
		<td><input type = "text" name = "title" required></td>
	</tr>
	
	<tr>
		<td>문의 내용 <span class="required-mark" aria-hidden="true">*</span></td>
		<td><textarea rows="4" cols="50" name="content" placeholder="문의 사항을 입력..." required></textarea></td>
	</tr>
	
	<tr>
		<td colspan="2" align="center"><input type = "submit" class="btn" value = "문의 사항 등록"></td>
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
