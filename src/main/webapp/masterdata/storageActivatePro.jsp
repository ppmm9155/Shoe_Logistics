<%@page import="common.AuthCheck"%>
<%@page import="masterdata.dao.StorageDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

    String user_id = (String) session.getAttribute("user_id");
    String msg = null;
    String url = "storageList.jsp";
    long storage_id = 0;

    // 로그인 및 관리자 권한 검사
    if(user_id == null || user_id.isBlank()){
        msg = "로그인이 필요합니다";
        url = "../user/login.jsp";
    }else if(!AuthCheck.hasPermission(user_id, 1)){
        msg = "관리자만 창고 운영을 재개할 수 있습니다";
        url = "../common/dashboard.jsp";
    }else if(!"POST".equals(request.getMethod())){
        msg = "창고 화면에서 다시 시도해 주세요";
    }

    // 창고 번호 유효성 검사
    if(msg == null){
        try {
            storage_id = Long.parseLong(request.getParameter("storage_id"));

            if(storage_id <= 0 || storage_id > 9999999999L){
                msg = "올바르지 않은 창고 번호입니다";
            }
        }catch(NumberFormatException e) {
            msg = "올바르지 않은 창고 번호입니다";
        }
    }

    // 창고 운영 재개
    if(msg == null){
        StorageDAO sdao = StorageDAO.getInstance();
        int cnt = sdao.activateStorage(storage_id, user_id);

        if(cnt == 1){
            msg = "창고 운영 재개 성공";
            url = "storageDetail.jsp?storage_id=" + storage_id;
        }else if(cnt == 0){
            msg = "창고가 존재하지 않거나 이미 운영 중입니다";
        }else if(cnt == -2){
            msg = "창고 운영을 재개할 권한이 없습니다";
            url = "../common/dashboard.jsp";
        }else{
            msg = "창고 운영 재개 실패";
        }
    }
%>

<script type="text/javascript">
    alert("<%=msg%>");
    location.href = "<%=url%>";
</script>
