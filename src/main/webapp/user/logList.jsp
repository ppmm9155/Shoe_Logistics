<%@page import="java.text.SimpleDateFormat"%>
<%@page import="common.AuthCheck"%>
<%@page import="common.RoleUtil"%>
<%@page import="common.Paging"%>
<%@page import="common.HtmlUtil" %>
<%@page import="user.bean.ActivityLogBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="user.dao.ActivityLogDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%!
	//활동 유형 한글 변환
    private String getActionName(String action) {

        if(action == null) return "-";

        switch(action) {
            case "LOGIN": return "로그인";
            case "LOGOUT": return "로그아웃";

            case "USER_CREATE": return "사용자 등록";
            case "USER_UPDATE": return "사용자 정보 수정";
            case "USER_ROLE_UPDATE": return "권한 변경";
            case "USER_ACTIVATE": return "계정 활성화";
            case "USER_DEACTIVATE": return "계정 비활성화";
            case "SUPPLIER_ACTIVATE": return "공급업체 계약 재활성화";
            case "SUPPLIER_TERMINATE": return "공급업체 계약 종료";
            case "SUPPLIER_AUTO_TERMINATE": return "공급업체 계약 자동 종료";
            case "SUPPLIER_CONTRACT_UPDATE": return "공급업체 계약 기간 변경";

            case "ORDER_REQUEST": return "발주 요청";
            case "APPROVE": return "발주 승인";
            case "REJECT": return "발주 반려";
            case "CANCEL": return "발주 취소";

            case "SHIP": return "배송 처리";
            case "RECEIVE": return "입고 처리";
            case "STOCK_IN": return "입고 처리";
            case "STOCK_OUT": return "출고 처리";

            case "PREPARE": return "상품 준비";
            case "SUPPLIER_REJECT": return "공급 불가";
            case "CLOSE": return "발주 종료";
            case "UPDATE_EXPECTED": return "납품 예정일 수정";
            case "DELIVER": return "배송 완료";
            case "DELIVERY_PROBLEM": return "배송 문제";
            case "CANCEL_SHIPMENT": return "배송 취소";
            case "REDELIVERY": return "재배송";
            case "REDELIVERY_WITHDRAW": return "재배송 철회";
            case "ISSUE_CREATE": return "업무 문제 등록";
            case "ISSUE_START": return "업무 문제 처리 시작";
            case "ISSUE_REPEAT": return "업무 문제 재발";
            case "EXPECTED_DATE_UPDATE": return "업무 문제 납품 예정일 변경";
            case "RESOLVE": return "업무 문제 해결";

            default: return action;
        }
    }
	//대상 유형 한글 변환
	private String getTargetName(String targetType) {

    if(targetType == null) return "-";

    switch(targetType) {
        case "USER": return "사용자";
        case "SUPPLIER": return "공급업체";
        case "STORAGE": return "창고";
        case "PRODUCT": return "상품";
        case "PRODUCT_VARIANT": return "상품 옵션";
        case "PURCHASE_ORDER": return "발주";
        case "SHIPMENT": return "배송";
        case "ORDER_ISSUE": return "업무 문제";
        case "STOCK_IO": return "입출고";
        case "INVENTORY": return "재고";
        case "INQUIRY": return "문의사항";

        default: return targetType;
    	}
	}
%>
    
<%
    request.setCharacterEncoding("UTF-8");
    	
	// 로그인 확인
    String loginUserId = (String) session.getAttribute("user_id");
	
 // 관리자 권한 확인
    if(!AuthCheck.hasPermission(loginUserId, 1)){
        response.sendError(403);
        return;
    }

    if (loginUserId == null || loginUserId.isBlank()) {
   		response.sendRedirect(request.getContextPath() + "/user/login.jsp");
    	return;
    }
    	
    // 검색 조건 받기
    String keyword = request.getParameter("keyword");
    String permission = request.getParameter("permission");
    String action = request.getParameter("action");

    // 활동 유형 목록 및 유효성 검사
    String[] defaultActions = { "ALL", "LOGIN", "LOGOUT", "USER_CREATE", "USER_UPDATE", "USER_ROLE_UPDATE", "USER_ACTIVATE", "USER_DEACTIVATE", "SUPPLIER_ACTIVATE", "SUPPLIER_TERMINATE", "SUPPLIER_AUTO_TERMINATE", "SUPPLIER_CONTRACT_UPDATE", "ORDER_REQUEST", "APPROVE", "REJECT", "CANCEL", "SHIP", "RECEIVE", "STOCK_IN", "STOCK_OUT", "RESOLVE", "PREPARE", "SUPPLIER_REJECT", "CLOSE", "UPDATE_EXPECTED", "DELIVER", "DELIVERY_PROBLEM", "CANCEL_SHIPMENT", "REDELIVERY", "REDELIVERY_WITHDRAW", "ISSUE_CREATE", "ISSUE_START", "ISSUE_REPEAT", "EXPECTED_DATE_UPDATE" };
    ArrayList<String> actions = new ArrayList<String>();
    for(String actionType : defaultActions){
        actions.add(actionType);
    }

    // DB에 실제로 등록된 활동 유형도 검색 목록에 포함
    ActivityLogDAO dao = ActivityLogDAO.getInstance();
    ArrayList<String> savedActions = dao.getActionTypes(loginUserId);
    if(savedActions != null){
        for(String actionType : savedActions){
            if(actionType != null && !actionType.isBlank() && !actions.contains(actionType)){
                actions.add(actionType);
            }
        }
    }
    boolean validAction = false;
    for(String actionType : actions){
        if(actionType.equals(action)){
            validAction = true;
            break;
        }
    }
    if(!validAction){
        action = "ALL";
    }

    if(keyword == null) keyword = "";

 	
    // 기본 선택 : 전체
    if(!"0".equals(permission) && !"1".equals(permission) && !"2".equals(permission) && !"3".equals(permission)){
        permission = "0";
    }

    // 선택한 권한 이름
    String permissionName = "";

    if("0".equals(permission)){
        permissionName = "전체";
    }else if("1".equals(permission)){
      permissionName = "관리자";
    }else if("3".equals(permission)){
      permissionName = "창고 관리자";
    }else if("2".equals(permission)){
       permissionName = "공급업체";
    }
    
 	// 권한별 활동 로그 조회 및 사용자 아이디 검색
    int count = dao.getActivityLogCount(permission, keyword, action);
    Paging logPaging = new Paging(request.getParameter("pageNum"), count);
    ArrayList<ActivityLogBean> lists = count < 0 ? null :
        dao.searchActivityLog(permission, keyword, action, logPaging.getStartRow(), logPaging.getEndRow());
    if(lists != null){
        request.setAttribute("paging", logPaging);
    }
    
 	// 실행 시간 출력 형식
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
    
 	request.setAttribute("pageTitle", "사용자 활동 기록");
%>    
<%@ include file="/common/top.jsp" %>
<h2>사용자 활동 기록</h2>
<div class="toolbar">
	<a href="logList.jsp?permission=0" class="<%="0".equals(permission) ? "btn" : "btn line"%>">
    	전체
	</a>
	
	<a href="logList.jsp?permission=1" class="<%="1".equals(permission) ? "btn" : "btn line"%>">
        관리자
    </a>

    <a href="logList.jsp?permission=3" class="<%="3".equals(permission) ? "btn" : "btn line"%>">
        창고 관리자
    </a>

    <a href="logList.jsp?permission=2" class="<%="2".equals(permission) ? "btn" : "btn line"%>">
        공급업체
    </a>

</div>
<!-- 사용자 검색 -->
<form method="get" action="logList.jsp" class="toolbar">
    <input type="hidden" name="permission" value="<%=permission%>" style="display:none;">

    <input type="text" name="keyword" placeholder="사용자 아이디 검색"
        value="<%=HtmlUtil.escape(keyword)%>" style="width:260px;">

    <select name="action">
<%
        for(String actionType : actions){
            String actionName = "ALL".equals(actionType) ? "전체 활동 유형" : getActionName(actionType);
            if("RECEIVE".equals(actionType) || "STOCK_IN".equals(actionType)){
                actionName += " (" + actionType + ")";
            }
%>
        <option value="<%=HtmlUtil.escape(actionType)%>" <%=actionType.equals(action) ? "selected" : ""%>><%=HtmlUtil.escape(actionName)%></option>
<%
        }
%>
    </select>

    <button type="submit" class="btn line">검색</button>

    <a href="logList.jsp?permission=<%=permission%>" class="btn line">초기화</a>
</form>
<br>

<h3><%=permissionName %> 활동 기록</h3>
조회된 활동 기록 : <%=lists == null ? 0 : count%> 건
<table>
    <tr>
        <th>번호</th>
        <th>실행자</th>
        <th>활동 유형</th>
        <th>대상</th>
        <th>상세 내용 및 사유</th>
        <th>실행 시간</th>
    </tr>

        <%
        if(lists == null){
    %>
        <tr>
            <td colspan="6" align="center">
                활동 기록 조회 중 오류가 발생했습니다.
            </td>
        </tr>

    <%
        }else if(lists.size() == 0){
    %>
        <tr>
            <td colspan="6" align="center">
                조회된 활동 기록이 없습니다.
            </td>
        </tr>

    <%
        }else{
            for(ActivityLogBean bean : lists){
    %>
        <tr>
            <td><%=bean.getLog_id()%></td>

            <td>
                <span class="role-label <%=RoleUtil.roleClass(bean.getPermission())%>"><%=HtmlUtil.escape(bean.getUser_id())%> (<%=RoleUtil.roleName(bean.getPermission())%>)</span>
            </td>

            <td><%=HtmlUtil.escape(getActionName(bean.getAction()))%></td>

            <td>
                <%=HtmlUtil.escape(getTargetName(bean.getTarget_type()))%>
                <%=bean.getTarget_id() == null ? "" : HtmlUtil.escape(bean.getTarget_id())%>
            </td>

            <td>
                <%=bean.getDescription() == null ? "-" : HtmlUtil.escape(bean.getDescription())%>
            </td>

            <td><%=bean.getCreated_at() == null ? "-" : sdf.format(bean.getCreated_at())%></td>
        </tr>

    <%
            }
        }
    %>

</table>
<jsp:include page="/common/paging.jsp" />
<%@ include file="/common/bottom.jsp" %>
