<%@page import="user.dao.UserDetailDAO"%>
<%@page import="user.bean.UserDetailBean"%>
<%@page import="user.bean.UserBean"%>
<%@page import="user.dao.UserDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

    // POST 요청 확인
    if(!"POST".equalsIgnoreCase(request.getMethod())){
        response.sendError(405);
        return;
    }

    // 로그인 여부 확인
    String loginUserId=(String)session.getAttribute("user_id");

    if(loginUserId==null || loginUserId.isBlank()){
        response.sendRedirect(request.getContextPath()+"/user/login.jsp");
        return;
    }

    // 사용자 계정 조회
    UserDAO udao=UserDAO.getInstance();
    UserBean ub=udao.getUser(loginUserId);

    if(ub==null || !"Y".equals(ub.getStatus())){
        response.sendError(403);
        return;
    }

    // 사용자 권한 확인
    if(ub.getPermission()!=1 && ub.getPermission()!=2
        && ub.getPermission()!=3){

        response.sendError(403);
        return;
    }

    // 수정할 개인정보 받기
    String name=request.getParameter("name");
    String email=request.getParameter("email");
    String phone=request.getParameter("phone");

    // null 및 공백 처리
    name = name==null ? "" : name.trim();
    email = email==null ? "" : email.trim();
    phone = phone==null ? "" : phone.trim();

    String msg = "";

    // 필수 입력 및 유효성 검사
    if(name.isBlank()){
        msg = "이름을 입력해 주세요.";

    }else if(name.length()>90){
        msg = "이름은 90자 이하로 입력해 주세요.";

    }else if(email.isBlank()){
        msg = "이메일을 입력해 주세요.";

    }else if(email.length()>254){
        msg = "이메일은 254자 이하로 입력해 주세요.";

    }else if(!email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")){
        msg = "올바른 이메일 형식을 입력해 주세요.";

    }else if(phone.isBlank()){
        msg = "전화번호를 입력해 주세요.";

    }else if(phone.length()>20){
        msg = "전화번호는 20자 이하로 입력해 주세요.";

    }else if(!phone.matches("^[0-9]+(-[0-9]+)*$")){
        msg = "올바른 전화번호 형식을 입력해 주세요.";
    }

    // 유효성 검사 실패
    if(!msg.equals("")){ %>

        <script type="text/javascript">
            alert("<%=msg%>");
            history.back();
        </script>

<%
        return;
    }

    // 사용자 상세정보 저장
    UserDetailBean udb=new UserDetailBean();

    udb.setUser_id(loginUserId);
    udb.setName(name);
    udb.setEmail(email);
    udb.setPhone(phone);

    UserDetailDAO uddao=UserDetailDAO.getInstance();

    int cnt=uddao.updateUserDetail(udb);

    // 수정 결과 확인
    if(cnt>0){ %>

        <script type="text/javascript">
            alert("정보 수정이 완료되었습니다.");
            location.href="myInfo.jsp";
        </script>

<% }else{ %>

        <script type="text/javascript">
            alert("정보 수정에 실패했습니다.");
            history.back();
        </script>

<% } %>