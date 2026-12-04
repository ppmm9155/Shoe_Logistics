<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<h2>로그인 화면</h2>

<form name="myform" method="post" action="loginPro.jsp">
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
            <td colspan="2" align="center">
                <input type="submit" value="로그인">
                <input type="reset" value="초기화">
            </td>
        </tr>
    </table>
</form>