<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="common.AuthCheck"%>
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
    if(msg == null){

        // 관리자인 경우
        if(isAdmin){

            // 전체 창고의 부족 재고 조회
            if(type.equals("low")){

                ilists = idao.getLowStockList(0);

            }else{

                // 전체 창고의 재고 조회
                ilists = idao.getInventoryList();

            }

        }

        // 창고 관리자인 경우
        else if(isStorageManager){

            // 담당 창고의 부족 재고 조회
            if(type.equals("low")){

                ilists = idao.getLowStockList(
                        sbean.getStorage_id());

            }else{

                // 담당 창고의 전체 재고 조회
                ilists = idao.getInventoryListByStorage(
                        sbean.getStorage_id());

            }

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

<button type="button"
        onclick="location.href='inventoryList.jsp?type=all'">
    전체 재고
</button>

<button type="button"
        onclick="location.href='inventoryList.jsp?type=low'">
    부족 재고
</button>

<p>전체 <%=ilists.size()%>건</p>

<!-- 재고 목록 출력 -->

<table border="1">

    <tr>
        <th>창고 번호</th>
        <th>창고명</th>
        <th>상품 번호</th>
        <th>상품명</th>
        <th>현재 재고</th>
        <th>안전 재고</th>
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
        <td><%=HtmlUtil.escape(ib.getStorage_name())%></td>
        <td><%=ib.getProduct_id()%></td>
        <td><%=HtmlUtil.escape(ib.getProduct_name())%></td>
        <td><%=ib.getQuantity()%></td>
        <td><%=ib.getSafety_stock()%></td>
        <td>
<%
            if(lowStock){
%>
                <span style="color:red;">부족</span>
<%
            }else{
%>
                정상
<%
            }
%>
        </td>

        <td><%=ib.getUpdated_at()%></td>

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

<%@ include file="/common/bottom.jsp" %>