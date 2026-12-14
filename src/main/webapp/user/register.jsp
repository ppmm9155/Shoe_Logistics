<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<% response.sendError(404); %>

<%-- 계정은 관리자 화면에서 등록하므로 공개 회원가입 폼을 비활성화함
<h2>회원가입</h2>
<form method="post" action="registerPro.jsp" name="myform">
	<table border="1" width="500" align="center">
		<tr>
			<td align="center">아이디</td>
			<td><input type="text" name="user_id"></td>
		</tr>
		<tr>
			<td align="center">비밀번호</td>
			<td><input type="password" name="user_pw"></td>
		</tr>
		<tr>
			<td align="center">비밀번호 확인</td>
			<td><input type="password" name="user_pw2"></td>
		</tr>
		<tr>
			<td align="center">이름</td>
			<td><input type="text" name="name"></td>
		</tr>
		<tr>
			<td align="center">이메일</td>
			<td><input type="text" name="email"></td>
		</tr>
		<tr>
			<td align="center">전화번호 ex)010-1234-5678</td>
			<td><input type="text" name="phone"></td>
		</tr>
		<tr>
			<td align="center">가입유형</td>
			<td>
				<input type="radio" name="permission" value="2" checked>공급 업체
				<input type="radio" name="permission" value="3">창고 관리
			</td>
		</tr>
		<tr>
			<td colspan="2" align="center">
				<input type="submit" class="btn" value="회원가입">			
				<input type="reset" class="btn line" value="초기화">			
			</td>
		</tr>
	</table>
</form>
--%>
