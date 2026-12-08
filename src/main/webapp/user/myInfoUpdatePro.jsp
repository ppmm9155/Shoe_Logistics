<%@page import="user.dao.UserDetailDAO"%>
<%@page import="user.bean.UserDetailBean"%>
<%@page import="user.bean.UserBean"%>
<%@page import="user.dao.UserDAO"%>
<%@page import="user.bean.SupplyManagerBean"%>
<%@page import="user.bean.StorageManagerBean"%>
<%@page import="user.dao.SupplyManagerDAO"%>
<%@page import="user.dao.StorageManagerDAO"%>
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

    if(ub.getPermission()!=1 && ub.getPermission()!=2
        && ub.getPermission()!=3){
        response.sendError(403);
        return;
    }

    // 수정할 정보 받기
    String name=request.getParameter("name");
    String email=request.getParameter("email");
    String phone=request.getParameter("phone");
    String supply_id=request.getParameter("supply_id");
    String storage_id=request.getParameter("storage_id");

    // 기본 유효성 검사
    if(name==null || name.isBlank()){ %>

        <script>
            alert("이름을 입력해주세요.");
            history.back();
        </script>

<%
        return;
    }

    // 소속 번호 확인
    long affiliationId=0;

    try{
        if(ub.getPermission()==2){
            affiliationId=Long.parseLong(supply_id);
        }else if(ub.getPermission()==3){
            affiliationId=Long.parseLong(storage_id);
        }
    }catch(NumberFormatException e){
        response.sendError(400);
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

    // 소속 수정 결과
    int managerCnt=1;

    // 개인정보 수정 성공 시 소속 수정
    if(cnt>0){

        // 공급업체 소속 수정
        if(ub.getPermission()==2){

            SupplyManagerBean smb=new SupplyManagerBean();

            smb.setUser_id(loginUserId);
            smb.setSupply_id(affiliationId);

            SupplyManagerDAO smdao=SupplyManagerDAO.getInstance();

            managerCnt=smdao.updateSupplyManager(smb);

        // 창고 소속 수정
        }else if(ub.getPermission()==3){

            StorageManagerBean stmb=new StorageManagerBean();

            stmb.setUser_id(loginUserId);
            stmb.setStorage_id(affiliationId);

            StorageManagerDAO smdao=StorageManagerDAO.getInstance();

            managerCnt=smdao.updateStorageManager(stmb);
        }
    }

    // 수정 결과 확인
    if(cnt>0 && managerCnt>0){ %>

        <script type="text/javascript">
            alert("정보 수정이 완료되었습니다.");
            location.href="myInfo.jsp";
        </script>

<% }else{ %>

        <script type="text/javascript">
            alert("일부 또는 전체 정보 수정에 실패했습니다.");
            history.back();
        </script>

<% } %>