<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<h2 align="center">공급업체 등록</h2>

<form method="post" action="supplierSavePro.jsp">
	<table border="1" width="500" align="center"> 
		<tr>
			<td align="center">공급업체명</td>
			<td><input type="text" name="supply_name"></td>
		</tr>
		<tr>
			<td align="center">주소</td>
			<td><input type="text" name="address"></td>
		</tr>
		<tr>
			<td align="center">전화번호</td>
			<td><input type="text" name="phone"></td>
		</tr>
		<tr>
			<td align="center">E-MAIL</td>
			<td><input type="text" name="email"></td>
		</tr>
		<tr>
			<td align="center">계약 시작일</td>
			<td><input type="date" name="contract_start_at"></td>
		</tr>
		<tr>
			<td align="center">계약 종료일</td>
			<td><input type="date" name="contract_end_at"></td>
		</tr>
		<tr>
			<td colspan="2" align="center">
				<input type="submit" value="등록">
				<input type="reset" value="초기화">
				 <input type="button" value="목록" onclick="location.href='supplierList.jsp'">
			</td>
		</tr>
	</table>
</form>