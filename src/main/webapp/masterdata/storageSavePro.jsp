<%@page import="common.AuthCheck"%>
<%@page import="masterdata.bean.StorageBean"%>
<%@page import="masterdata.dao.StorageDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
request.setCharacterEncoding("UTF-8");

String loginUserId = (String)session.getAttribute("user_id");

if(loginUserId == null || loginUserId.trim().equals("")) {
    response.sendRedirect(request.getContextPath() + "/user/login.jsp");
    return;
}

if(!AuthCheck.hasPermission(loginUserId, 1)) {
    response.sendError(403);
    return;
}

if(!request.getMethod().equalsIgnoreCase("POST")) {
    response.sendError(405);
    return;
}

// 전달받은 정보
String mode = request.getParameter("mode");

String storage_name = request.getParameter("storage_name");
String address = request.getParameter("address");
String phone = request.getParameter("phone");

String storage_id = request.getParameter("storage_id");

String msg = "";
String url = "storageList.jsp";

long storageId = 0;

// 등록과 수정 모드 확인
if(mode == null ||
        (!mode.equals("insert") && !mode.equals("update"))) {
    msg = "잘못된 요청입니다.";

}

// 수정할 창고 번호 확인
if(msg.equals("") && mode.equals("update")) {
    try {
        storageId = Long.parseLong(storage_id);
    } catch(Exception e) {
        storageId = 0;
    }
    if(storageId <= 0 || storageId > 9999999999L) {
        msg = "올바르지 않은 창고 번호입니다.";
    }
}

// 필수 입력값 확인
if(msg.equals("")) {
    if(storage_name == null || storage_name.trim().equals("")
            || address == null || address.trim().equals("")) {
        msg = "창고 이름과 주소를 입력해 주세요.";
    } else {
        storage_name = storage_name.trim();
        address = address.trim();

        if(phone != null) {
            phone = phone.trim();
        }

        // 창고명 글자 수 확인
        if(storage_name.length() > 300) {
            msg = "창고 이름은 300자 이내로 입력해 주세요.";
        }

        // 주소 글자 수 확인
        else if(address.length() > 750) {
            msg = "창고 주소는 750자 이내로 입력해 주세요.";
        }

        // 전화번호 확인
        else if(phone != null && !phone.equals("")
                && (phone.length() > 20
                || !phone.matches("[0-9+() -]{7,20}"))) {
            msg = "전화번호 형식을 확인해 주세요.";
        }
    }
}

// DB 저장 처리
if(msg.equals("")) {
    StorageBean bean = new StorageBean();

    bean.setStorage_name(storage_name);
    bean.setAddress(address);

    if(phone == null || phone.equals("")) {
        bean.setPhone(null);
    } else {
        bean.setPhone(phone);
    }

    StorageDAO dao = StorageDAO.getInstance();

    int cnt = -1;

    if(mode.equals("insert")) {

        cnt = dao.insertStorage(bean);

        if(cnt > 0) {
            msg = "창고 등록 성공";
            url = "storageList.jsp";
        } else {
            msg = "창고 등록 실패";
            url = "storageForm.jsp?mode=insert";
        }
    } else {
        bean.setStorage_id(storageId);

        cnt = dao.updateStorage(bean);

        if(cnt > 0) {
            msg = "창고 수정 성공";
            url = "storageDetail.jsp?storage_id=" + storageId;
        } else if(cnt == 0) {
            msg = "수정할 창고가 없거나 비활성화된 창고입니다.";
            url = "storageList.jsp";
        } else {
            msg = "창고 수정 실패";
            url = "storageForm.jsp?mode=update&storage_id=" + storageId;
        }
    }
}
%>
<script>
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>