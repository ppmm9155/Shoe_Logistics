<%@ page import="common.AuthCheck" %>
<%@ page import="common.HtmlUtil" %>
<%@ page import="masterdata.bean.StorageBean" %>
<%@ page import="masterdata.dao.StorageDAO" %>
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

String mode = request.getParameter("mode");

if(mode == null || mode.trim().equals("")) {
    mode = "insert";
}

String msg = null;
long storageId = 0;

StorageBean storage = null;

String url = "storageList.jsp";

// 등록과 수정 모드 확인
if(!mode.equals("insert") && !mode.equals("update")) {
    msg = "잘못된 요청입니다.";
}

// 수정 모드라면 기존 창고 정보 조회
if(msg == null && mode.equals("update")) {
    try {
        storageId = Long.parseLong(request.getParameter("storage_id"));
    } catch(NumberFormatException e) {
        storageId = 0;
    }
    if(storageId <= 0 || storageId > 9999999999L) {
        msg = "창고 번호를 확인해 주세요.";
    } else {
        storage = StorageDAO.getInstance().getStorage(storageId);
        if(storage == null) {
            msg = "창고 정보를 찾을 수 없습니다.";
        } else if(!"Y".equals(storage.getStatus())) {
            msg = "비활성화된 창고는 수정할 수 없습니다.";
        }
    }
}
if(msg == null) {
    request.setAttribute("pageTitle",
        mode.equals("insert") ? "창고 등록" : "창고 수정");

%>

<%@ include file="/common/top.jsp" %>

<script src="<%=HtmlUtil.escape(request.getContextPath() + "/assets/js/validation.js")%>"></script>

<script>
    function checkStorageForm() {

        var form = document.forms["register_storage"];

        if(!checkRequired(form.storage_name, '창고 이름'))
            return false;

        if(!checkMaxLength(form.storage_name, '창고 이름', 300))
            return false;

        if(!checkRequired(form.address, '창고 주소'))
            return false;

        if(!checkMaxLength(form.address, '창고 주소', 750))
            return false;

        if(!checkMaxLength(form.phone, '전화번호', 20))
            return false;

        return true;
    }
</script>

<h2><%=mode.equals("insert") ? "창고 등록" : "창고 수정"%></h2>

<div class="form-box">

    <form name="register_storage"
          method="post"
          action="storageSavePro.jsp"
          onsubmit="return checkStorageForm();">

        <input type="hidden" name="mode" value="<%=mode%>">

        <% if(mode.equals("update")) { %>

            <input type="hidden"
                   name="storage_id"
                   value="<%=storage.getStorage_id()%>">
        <% } %>

        <div class="form-row">
            <label>창고 이름 <span class="required-mark" aria-hidden="true">*</span></label>

            <input type="text"
                   name="storage_name"
                   maxlength="300"
                   value="<%=storage != null
                       ? HtmlUtil.escape(storage.getStorage_name()) : ""%>"
                   required>
        </div>

        <div class="form-row">
            <label>창고 주소 <span class="required-mark" aria-hidden="true">*</span></label>

            <input type="text"
                   name="address"
                   maxlength="750"
                   value="<%=storage != null
                       ? HtmlUtil.escape(storage.getAddress()) : ""%>"
                   required>
        </div>

        <div class="form-row">
            <label>전화번호</label>

            <input type="tel"
                   name="phone"
                   maxlength="20"
                   pattern="[0-9+() -]{7,20}"
                   value="<%=storage != null
                       ? HtmlUtil.escape(storage.getPhone()) : ""%>"
                   placeholder="예: 02-1234-5678">
        </div>

        <% if(mode.equals("update")) { %>
            <div class="form-row">
                <label>운영 상태</label>

                <input type="text"
                       value="운영 중"
                       readonly>
            </div>
        <% } %>
        <div style="display:flex; gap:8px; justify-content:flex-end; margin-top:16px;">

            <a href="<%=mode.equals("update")
                ? "storageDetail.jsp?storage_id=" + storageId
                : "storageList.jsp"%>"
               class="btn line">

                취소

            </a>
            <button type="submit" class="btn">
                <%=mode.equals("insert") ? "창고 등록" : "창고 수정"%>
            </button>
        </div>
    </form>
</div>
<%@ include file="/common/bottom.jsp" %>
<%
} else {
%>
<script>
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>
<%
}
%>