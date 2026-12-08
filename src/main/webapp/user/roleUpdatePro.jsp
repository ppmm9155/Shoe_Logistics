<%@page import="common.AuthCheck"%>
<%@page import="user.bean.UserBean"%>
<%@page import="user.dao.UserDAO"%>
<%@page import="masterdata.bean.SupplierBean"%>
<%@page import="masterdata.bean.StorageBean"%>
<%@page import="masterdata.dao.SupplierDAO"%>
<%@page import="masterdata.dao.StorageDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

    // POST 요청 확인
    if(!"POST".equalsIgnoreCase(request.getMethod())){
        response.sendError(405);
        return;
    }

    // 로그인 확인
    String loginUserId = (String)session.getAttribute("user_id");

    if(loginUserId == null || loginUserId.isBlank()){
        response.sendRedirect(request.getContextPath()+"/user/login.jsp");
        return;
    }

    // 관리자 권한 확인
    if(!AuthCheck.hasPermission(loginUserId, 1)){
        response.sendError(403);
        return;
    }

    // 변경 대상 사용자 아이디
    String user_id = request.getParameter("user_id");

    if(user_id == null || user_id.isBlank()){
        response.sendError(400);
        return;
    }

    // 본인의 권한 변경 방지
    if(loginUserId.equals(user_id)){
        response.sendError(403);
        return;
    }

    // 변경 대상 사용자 조회
    UserDAO udao = UserDAO.getInstance();
    UserBean ub = udao.getUser(user_id);

    if(ub == null){
        response.sendError(404);
        return;
    }

    // 변경할 권한 및 소속 번호
    int permission = 0;
    long supply_id = 0;
    long storage_id = 0;

    String msg = "";

    try{
        permission = Integer.parseInt(request.getParameter("permission"));
        if(permission == 2){
            supply_id = Long.parseLong(request.getParameter("supply_id"));
        }else if(permission == 3){
            storage_id = Long.parseLong( request.getParameter("storage_id"));
        }
    }catch(NumberFormatException e){
        msg = "권한 및 소속을 올바르게 선택해 주세요.";
    }

    // 권한 범위 검사
    if(msg.equals("")){
        if(permission < 1 || permission > 3){
            msg = "올바른 권한을 선택해 주세요.";
        }

        // 공급업체 유효성 검사
        else if(permission == 2){

            SupplierDAO sdao = SupplierDAO.getInstance();
            SupplierBean sb = sdao.getSupplier(supply_id);

            if(sb == null || !"ACTIVE".equals(sb.getStatus())){
                msg = "계약 중인 공급업체를 선택해 주세요.";
            }
        }

        // 창고 유효성 검사
        else if(permission == 3){
            StorageDAO stdao = StorageDAO.getInstance();
            StorageBean sb = stdao.getStorage(storage_id);
            if(sb == null || !"Y".equals(sb.getStatus())){
                msg = "운영 중인 창고를 선택해 주세요.";
            }
        }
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

    // 전달받은 데이터 확인 (테스트용)
    System.out.println("변경 요청 관리자 : " + loginUserId);
    System.out.println("변경 대상 사용자 : " + user_id);
    System.out.println("기존 권한 : " + ub.getPermission());
    System.out.println("변경할 권한 : " + permission);
    System.out.println("공급업체 번호 : " + supply_id);
    System.out.println("창고 번호 : " + storage_id);

    // TODO : 권한 및 소속 변경 DAO 연결
%>