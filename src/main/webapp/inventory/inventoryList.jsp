<%@page import="common.DateUtil"%>
<%@ page import="common.StorageUtil" %>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="common.AuthCheck"%>
<%@page import="common.Paging"%>
<%@page import="inventory.bean.InventoryBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="user.bean.StorageManagerBean"%>
<%@page import="masterdata.dao.StorageDAO"%>
<%@page import="inventory.dao.InventoryDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	//로그인 사용자
	String user_id = (String) session.getAttribute("user_id");
	
	String getContextPath = request.getContextPath();

	String msg = null;
	String url = null;
	
	//권한 검사용
	boolean isAdmin = false;
    boolean isStorageManager = false;

	InventoryDAO idao = InventoryDAO.getInstance();
	StorageDAO sdao = StorageDAO.getInstance();
	StorageManagerDAO smdao = StorageManagerDAO.getInstance();
	
	StorageManagerBean sbean = null;
	
	ArrayList<InventoryBean> ilists = new ArrayList<InventoryBean>();
	
	// 전체 재고 또는 부족 재고 조회 구분
    String type = request.getParameter("type");

    if(type == null){
        type = "all";
    }
	
	// 로그인 확인
	if(user_id == null || user_id.isBlank()){
		
		msg = "로그인이 필요합니다";
        url = getContextPath + "/user/login.jsp";
		
	}else{ //로그인 확인 되면
		//사용자 권한 검사
        isAdmin = AuthCheck.hasPermission(user_id, 1);
        isStorageManager = AuthCheck.hasPermission(user_id, 3);
        
		
        //관리자 및 창고 관리자만 조회가능
        if(!isAdmin && !isStorageManager){
        	msg = "관리자와 창고 관리자만 조회할 수 있습니다";
            url = getContextPath + "/common/dashboard.jsp";
        }
        
        // 담당 창고 관리자 소속 조회
        else if(isStorageManager){

            sbean = smdao.getStorageManager(user_id);

            if(sbean == null || sbean.getStorage_id() <= 0){

                msg = "담당하는 창고가 없습니다";
                url = getContextPath + "/common/dashboard.jsp";

            }

        }

    } // 로그인 및 권한 검사 종료

    // 조회 유형 유효성 검사
    if(msg == null){

        if(!type.equals("all") && !type.equals("low")){

            msg = "잘못된 조회 유형입니다";
            url = getContextPath + "/inventory/inventoryList.jsp";

        }

    } 


    // 권한별 재고 목록 조회
    int inventoryCount = 0;
    if(msg == null){
        long storage_id = isAdmin ? 0 : sbean.getStorage_id();
        boolean lowStock = "low".equals(type);
        inventoryCount = idao.getInventoryCount(storage_id, lowStock);
        
        Paging inventoryPaging = new Paging(request.getParameter("pageNum"), inventoryCount);
        
        if(inventoryCount >= 0){
            ilists = idao.getInventoryList(storage_id, lowStock,
                inventoryPaging.getStartRow(), inventoryPaging.getEndRow());
        }
        if(inventoryCount < 0 || ilists == null){
            msg = "재고 목록 조회 중 오류가 발생했습니다";
            url = getContextPath + "/common/dashboard.jsp";
        }else{
            request.setAttribute("paging", inventoryPaging);
        }
    }

    // 오류 메시지 및 화면 이동
    if(msg != null){
	%>
	<script type="text/javascript">
		alert("<%=msg%>");
       	location.href = "<%=url%>";
	</script>
	<%
		return;
    }    
    request.setAttribute("pageTitle", "재고 관리");

%>
<%@ include file="/common/top.jsp" %>

<h2>재고 목록</h2>

<!-- 전체 재고 및 부족 재고 조회 버튼 -->

<div class="toolbar">
    <a href="inventoryList.jsp?type=all" class="<%="all".equals(type) ? "btn" : "btn line"%>">전체 재고</a>
    <a href="inventoryList.jsp?type=low" class="<%="low".equals(type) ? "btn" : "btn line"%>">부족 재고</a>
</div>

<p class="list-count">조회 결과 <strong><%=inventoryCount%></strong>건</p>

<!-- 재고 목록 출력 -->

<div class="list-table-wrap">
<table class="list-table">

    <tr>
        <th>창고 번호</th>
        <th>창고명</th>
        <th>상품 번호</th>
        <th>상품명</th>
        <th class="num-cell">현재 재고 (켤레)</th>
        <th class="num-cell">안전 재고 (켤레)</th>
        <th>재고 상태</th>
        <th>갱신 일시</th>
        <th>상세 조회</th>
    </tr>

<%

    // 조회된 재고가 없는 경우
    if(ilists.size() == 0){
%>
    <tr>
        <td colspan="9">조회된 재고가 없습니다</td>
    </tr>
<%
    }else{
        for(InventoryBean ib : ilists){

            // 현재 재고가 안전 재고보다 작은 경우 부족 재고
            boolean lowStock = ib.getQuantity() < ib.getSafety_stock();

%>

    <tr>
        <td><%=ib.getStorage_id()%></td>
        <td><span class="<%=isAdmin ? "storage-label " + StorageUtil.colorClass(ib.getStorage_id()) : ""%>"><%=HtmlUtil.escape(StorageUtil.label(ib.getStorage_name(), ib.getStorage_id()))%></span></td>
        <td><%=ib.getProduct_id()%></td>
        <td><%=HtmlUtil.escape(ib.getProduct_name())%></td>
        <td class="num-cell"><%=String.format("%,d", ib.getQuantity())%></td>
        <td class="num-cell"><%=String.format("%,d", ib.getSafety_stock())%></td>
        <td>
<span class="badge <%=lowStock ? "no" : "ok"%>"><%=lowStock ? "부족" : "정상"%></span>
        </td>

        <td><%=DateUtil.dateTime(ib.getUpdated_at())%></td>

        <td>
            <a href="inventoryDetail.jsp?storage_id=<%=ib.getStorage_id()%>&amp;product_id=<%=ib.getProduct_id()%>">
                상세 조회
            </a>
        </td>

    </tr>
<%

        }//for

    }//else

%>

</table>
</div>

<jsp:include page="/common/paging.jsp" />
<%@ include file="/common/bottom.jsp" %>