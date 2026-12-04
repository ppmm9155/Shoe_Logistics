<%@page import="common.AuthCheck"%>
<%@page import="java.net.URLEncoder"%>
<%@page import="user.bean.UserBean"%>
<%@page import="user.bean.UserDetailBean"%>
<%@page import="user.bean.SupplyManagerBean"%>
<%@page import="user.bean.StorageManagerBean"%>
<%@page import="user.dao.UserDAO"%>
<%@page import="user.dao.UserDetailDAO"%>

<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

    // 로그인 및 관리자 확인
    String loginUserId = (String)session.getAttribute("user_id");

    if(loginUserId == null || loginUserId.isBlank()) {
        response.sendRedirect(request.getContextPath() + "/user/login.jsp");
        return;
    }

    UserDAO udao = UserDAO.getInstance();

    if(!AuthCheck.hasPermission(loginUserId, 1)) {
        response.sendError(403);
        return;
    }

    if(!request.getMethod().equalsIgnoreCase("POST")) {
        response.sendError(405);
        return;
    }
    // 전달받은 데이터
    String mode = request.getParameter("mode");

    String user_id = request.getParameter("user_id");
    String user_pw = request.getParameter("user_pw");
    String name = request.getParameter("name");
    String email = request.getParameter("email");
    String phone = request.getParameter("phone");

    // Bean 객체 생성
    UserBean ub = new UserBean();
    UserDetailBean udb = new UserDetailBean();

    ub.setUser_id(user_id);
    udb.setUser_id(user_id);

    udb.setName(name);
    udb.setEmail(email);
    udb.setPhone(phone);

    int cnt = -1;

    String msg = "";
    String url = "userList.jsp";

    // 신규 사용자 등록
    if("insert".equals(mode)) {

        if(user_id == null || user_id.trim().equals("")
            || user_pw == null || user_pw.trim().equals("")
            || name == null || name.trim().equals("")
            || email == null || email.trim().equals("")
            || phone == null || phone.trim().equals("")) {

            msg = "필수 항목을 입력해 주세요.";
        }
        else {
            int permission = 0;

            try {
                permission = Integer.parseInt(
                    request.getParameter("permission"));
            }
            catch(Exception e) {
                permission = 0;
            }

            if(permission < 1 || permission > 3) {

                msg = "올바른 권한을 선택해 주세요.";
            }
            else {
                ub.setUser_pw(user_pw);
                ub.setPermission(permission);

                SupplyManagerBean smb = null;
                StorageManagerBean stmb = null;

                if(permission == 2) {
                    try {
                        long supply_id = Long.parseLong(
                            request.getParameter("supply_id"));

                        smb = new SupplyManagerBean();
                        smb.setUser_id(user_id);
                        smb.setSupply_id(supply_id);
                    }
                    catch(Exception e) {
                        msg = "공급업체를 선택해 주세요.";
                    }
                }
                else if(permission == 3) {

                    try {
                        long storage_id = Long.parseLong(
                            request.getParameter("storage_id"));

                        stmb = new StorageManagerBean();
                        stmb.setUser_id(user_id);
                        stmb.setStorage_id(storage_id);
                    }
                    catch(Exception e) {
                        msg = "담당 창고를 선택해 주세요.";
                    }
                }
                if(msg.equals("")) {

                    cnt = udao.insertUser(ub, udb, smb, stmb);

                    if(cnt == 1) {

                        msg = "사용자 등록 성공";
                        url = "userDetail.jsp?user_id="
                            + URLEncoder.encode(user_id, "UTF-8");
                    }
                    else if(cnt == 0) {
                        msg = "이미 사용 중인 아이디입니다.";
                    }
                    else {

                        msg = "사용자 등록 실패";
                    }
                }
            }
        }
    }
    // 기존 사용자 정보 수정
    else if("update".equals(mode)) {

        if(user_id == null || user_id.trim().equals("")
            || name == null || name.trim().equals("")
            || email == null || email.trim().equals("")
            || phone == null || phone.trim().equals("")) {
            msg = "필수 항목을 입력해 주세요.";
        }
        else {

            UserDetailDAO uddao = UserDetailDAO.getInstance();

            cnt = uddao.updateUserDetail(udb);

            if(cnt == 1) {
                msg = "사용자 정보 수정 성공";
                url = "userDetail.jsp?user_id="
                    + URLEncoder.encode(user_id, "UTF-8");
            }
            else {
                msg = "사용자 정보 수정 실패";
            }
        }
    }
    else {
        msg = "잘못된 요청입니다.";
    }
%>

<script type="text/javascript">
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>
