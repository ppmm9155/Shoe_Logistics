<%@page import="user.bean.StorageManagerBean"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="common.AuthCheck"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    
<%
    request.setCharacterEncoding("UTF-8");

    String msg = null;
    String url = "productList.jsp";
    String userId = (String) session.getAttribute("user_id");
    int permission = 0;

    // 세션 아이디로 현재 계정의 권한을 확인
    if (userId == null || userId.isBlank()) {
        msg = "로그인이 필요합니다.";
        url = "../user/login.jsp";
    } else if (AuthCheck.hasPermission(userId, 1)) {
        permission = 1;
    } else if (AuthCheck.hasPermission(userId, 3)) {
        permission = 3;
    } else {
    	msg = "창고 등록 및 수정 권한이 없습니다.";
        url = "storageList.jsp";
    }
    
    Long storage_manager_Id = null;
    if (permission == 3) {
    	 StorageManagerBean manager = StorageManagerDAO.getInstance().getStorageManager(userId);
        if (manager == null) {
            msg = "소속 창고업체 정보를 찾을 수 없습니다.";
            url = "../common/dashboard.jsp";
        } else {
        	storage_manager_Id = manager.getStorage_id();
        }
    }
    if (msg != null) {
%>
<script>
    alert('<%= msg %>');
    location.href = '<%= url %>';
</script>
<%
        return;
    }
%>
<%@ include file="/common/top.jsp" %>
<script src="<%=request.getContextPath()%>/assets/js/validation.js"></script>

<script>
	function check() {
		const form = document.register_storage;
		if(!checkRequired(form.storage_name,'창고명'))
			return false;
		if(!checkRequired(form.address,'창고 주소'))
			return false;
		if(!checkRequired(form.phone,'전화번호'))
			return false;
		if (form.phone.value.trim() !== '' && !checkPhone(form.phone, '전화번호'))
		    return false;
	}
</script>

<h2>창고 등록</h2>
 
<form name="register_storage" method="post" action="storageSavePro.jsp"
      onsubmit="return check();" class="form-box">
    <input type="hidden" name="check" value="1">

    <div class="form-row">
        <label>창고 이름 *</label>
        <input type="text" name="storage_name" maxlength="100" placeholder="예: 테스트 제1창고">
    </div>

    <div class="form-row">
        <label>창고 주소 *</label>
        <input type="text" name="address" maxlength="250" placeholder="예: 경기도 OO시 OO로 123">
    </div>

    <div class="form-row">
        <label>창고 전화번호 *</label>
        <input type="text" name="phone" maxlength="20" placeholder="예: 031-1234-5678">
    </div>

    <div style="display: flex; gap: 8px; justify-content: flex-end; margin-top: 16px;">
        <a href="storageList.jsp" class="btn line">취소</a>
        <button type="submit" class="btn">창고 등록</button>
    </div>
</form>

<%@ include file="/common/bottom.jsp" %>