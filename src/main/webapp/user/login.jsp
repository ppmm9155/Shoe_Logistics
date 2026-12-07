<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<%-- 로그인 전 화면은 로그인 검사가 있는 top.jsp를 포함하지 않습니다. --%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>로그인 | 창고·공급 관리 시스템</title>
<link rel="stylesheet"
    href="<%= common.HtmlUtil.escape(request.getContextPath()
            + "/assets/css/style.css") %>">
</head>
<body>
<section id="login" class="screen active">
    <div class="login-box">
        <h1>창고·공급 관리 시스템</h1>
        <p class="sub">아이디와 비밀번호를 입력하세요</p>

        <form name="myform" method="post" action="loginPro.jsp">
            <label for="user_id">아이디</label>
            <input type="text" id="user_id" name="user_id"
                autocomplete="username" required>

            <label for="user_pw">비밀번호</label>
            <input type="password" id="user_pw" name="user_pw"
                autocomplete="current-password" required>

            <button type="submit" class="btn-login">로그인</button>
            <button type="reset" class="btn line">초기화</button>
        </form>
    </div>
</section>
</body>
</html>
