<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<%@ include file="/common/top.jsp" %>
<h2>문의사항 등록</h2>
<style>
	table{
		
		
	}
</style>
<form name="sub_Inquiry" method = "post" action = "sub_InquiryPro.jsp">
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
<%@ include file="/common/bottom.jsp" %>