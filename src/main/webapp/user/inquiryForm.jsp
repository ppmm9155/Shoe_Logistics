<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<script src="<%=request.getContextPath()%>/assets/js/validation.js"></script>
<script>
function checkInquiry(form) {
    if (!checkRequired(form.user_id, "작성자 id")) return false;
    if (!checkRequired(form.title, "문의 사항 제목")) return false;
    if (!checkMaxLength(form.title, "문의 사항 제목", 100)) return false;
    if (!checkRequired(form.content, "문의 내용")) return false;
    if (!checkMaxLength(form.content, "문의 내용", 1000)) return false;
    return true;
}
</script>
<h2>문의사항 등록</h2>
<style>
	table{
		
		
	}
</style>


<form name="sub_Inquiry" method = "post" action = "inquiryPro.jsp" onsubmit="return checkInquiry(this);">
<table border = "1">
	<tr>
		<td>작성자 id</td>
		<td><input type = "text" name = user_id value = "supplier01"></td>
	</tr>
	<!-- 아마 여기 부분은 로그인 부분 만들면 수정해야할 것 같습니다 -->
	<tr>
		<td>문의 사항 제목</td>
		<td><input type = "text" name = "title"></td>
	</tr>
	
	<tr>
		<td>문의 내용</td>
		<td><textarea rows="4" cols="50" name="content" placeholder="문의 사항을 입력..."></textarea></td>
	</tr>
	
	<tr>
		<td colspan="2" align="center"><input type = "submit" value = "문의 사항 등록"></td>
	</tr>
</table>
</form>