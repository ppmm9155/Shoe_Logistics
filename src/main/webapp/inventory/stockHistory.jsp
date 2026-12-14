<%@page import="common.DateUtil"%>
<%@ page import="common.StorageUtil" %>
<%@page import="common.AuthCheck"%>
<%@page import="common.Paging"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="user.bean.StorageManagerBean"%>
<%@page import="inventory.dao.StockIODAO"%>
<%@page import="inventory.bean.StockIOBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.time.LocalDate"%>
<%@page import="java.time.format.DateTimeParseException"%>
<%@page import="masterdata.dao.StorageDAO"%>
<%@page import="masterdata.bean.StorageBean"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%

	// 로그인검사 -> 권한 검사 -> 담당 창고 조회 -> 검색용 value 가져오기 -> 
	// -> 관리자 창고 선택 처리  -> 입출고 유형 및 날짜 검사
	// 검사 및 권한 다통과하면 -> getStockHistory() 호출

    // 로그인 사용자
    String user_id = (String) session.getAttribute("user_id");

    String getContextPath = request.getContextPath();

    String msg = null;
    String url = null;

    // 권한 검사용
    boolean isAdmin = false;
    boolean isStorageManager = false;

    StockIODAO idao = StockIODAO.getInstance();
    StorageManagerDAO smdao = StorageManagerDAO.getInstance();

    StorageManagerBean sbean = null;

    ArrayList<StockIOBean> lists = new ArrayList<StockIOBean>();
    
    //창고 리스트와 sdao
    StorageDAO sdao = StorageDAO.getInstance();
    ArrayList<StorageBean> slists = new ArrayList<StorageBean>();
    
    // 조회할 창고 번호 (0이면 전체 창고)
    long storage_id = 0;

    // 로그인 확인
    if(user_id == null || user_id.isBlank()){

        msg = "로그인이 필요합니다";
        url = getContextPath + "/user/login.jsp";

    }else{ //로그인 이후

        // 사용자 권한 검사
        isAdmin = AuthCheck.hasPermission(user_id, 1);
        isStorageManager = AuthCheck.hasPermission(user_id, 3);

        // 관리자 및 창고 관리자만 조회 가능
        if(!isAdmin && !isStorageManager){
            msg = "관리자와 창고 관리자만 조회할 수 있습니다";
            url = getContextPath + "/common/dashboard.jsp";

        }

        // 창고 관리자 담당 창고 조회
        else if(isStorageManager){

            sbean = smdao.getStorageManager(user_id);

            if(sbean == null || sbean.getStorage_id() <= 0){

                msg = "담당하는 창고가 없습니다";
                url = getContextPath + "/common/dashboard.jsp";

            }else{
                // 담당 창고 번호 저장
                storage_id = sbean.getStorage_id();

            }

        }

    }

   	//검색용 
	String keyword = request.getParameter("keyword");
	String io_type = request.getParameter("io_type");
	String startDate = request.getParameter("startDate");
	String endDate = request.getParameter("endDate");

	// 검색 기본값 설정
	if (keyword == null) {
		keyword = "";
	}

	if (io_type == null) {
		io_type = "all";
	}

	if (startDate == null) {
		startDate = "";
	}

	if (endDate == null) {
		endDate = "";
	}

	// 관리자만 창고를 선택하여 조회 가능
	if (msg == null && isAdmin) {
		String storageParam = request.getParameter("storage_id");
		if (storageParam != null && !storageParam.isBlank()) {
			try {
				storage_id = Long.parseLong(storageParam);
				
				//창고 있는지없는지
				if (storage_id < 0) {
					
					msg = "잘못된 창고 번호입니다";
					url = getContextPath + "/inventory/stockHistory.jsp";
		}
			} catch (Exception e) {
				msg = "잘못된 창고 번호입니다";
				url = getContextPath + "/inventory/stockHistory.jsp";
			}

		}

	}

	// 입출고 유형 검사
	if (msg == null) {
		if (!io_type.equals("all") && !io_type.equals("IN") && !io_type.equals("OUT")) {
			
			msg = "잘못된 입출고 유형입니다";
			url = getContextPath + "/inventory/stockHistory.jsp";
		}

	}

	// 검색 날짜 유효성 검사
	if (msg == null) {
		try {
			LocalDate start = null;
			LocalDate end = null;
			
			if (!startDate.isBlank()) {
				
				start = LocalDate.parse(startDate);
				
			}
			
			if (!endDate.isBlank()) {
			
				end = LocalDate.parse(endDate);
			}

			// 시작일이 종료일보다 늦은 경우
			if (start != null && end != null && start.isAfter(end)) {
				msg = "시작일은 종료일보다 늦을 수 없습니다";
				url = getContextPath + "/inventory/stockHistory.jsp";
			}
			
		}catch(DateTimeParseException e) {
			msg = "잘못된 날짜 형식입니다";
			url = getContextPath + "/inventory/stockHistory.jsp";
		}

	}
	// 입출고 이력 조회
	if (msg == null) {
		// getStockHistory 호출
		int count = idao.getStockHistoryCount(storage_id, keyword, io_type, startDate, endDate);
        Paging historyPaging = new Paging(request.getParameter("pageNum"), count);
        if(count >= 0){
            lists = idao.getStockHistory(storage_id, keyword, io_type, startDate, endDate,
                historyPaging.getStartRow(), historyPaging.getEndRow());
        }
        if(count < 0 || lists == null){
            msg = "입출고 이력 조회 중 오류가 발생했습니다";
            url = getContextPath + "/common/dashboard.jsp";
        }else{
            request.setAttribute("paging", historyPaging);
            request.setAttribute("historyCount", count);
        }

	}
	
	// 관리자만 창고 목록 조회
	if(msg == null && isAdmin){

	    slists = sdao.selectStorageDAO();

	}

	// 오류 메시지 및 화면 이동
	if (msg != null) {
%>
    <script type="text/javascript">
        alert("<%=msg%>");
        location.href = "<%=url%>";
    </script>
<%
        return;
    }

    String historyTitle = "IN".equals(io_type) ? "입고 완료 이력" : "물류 이력관리";
    request.setAttribute("pageTitle", historyTitle);

%>

<%@ include file="/common/top.jsp" %>

<h2><%=historyTitle%></h2>

<form action="stockHistory.jsp" method="get" class="list-filter">

    <table border="1">

        <tr>
            <th>조회 기간</th>
            <td>
                <input type="date" name="startDate"
                       value="<%=HtmlUtil.escape(startDate)%>">

                ~

                <input type="date" name="endDate"
                       value="<%=HtmlUtil.escape(endDate)%>">
            </td>
        </tr>

        <tr>
            <th>창고</th>
            <td>

<%
                // 관리자는 창고 선택 가능
                if(isAdmin){
%>

                    <select name="storage_id">

                        <option value="0">전체 창고</option>

<%
                        for(StorageBean sb : slists){
%>

                        <option value="<%=sb.getStorage_id()%>"
                            <%=storage_id == sb.getStorage_id()
                                ? "selected" : ""%>>

                            <%=HtmlUtil.escape(StorageUtil.label(sb.getStorage_name(), sb.getStorage_id()))%>

                        </option>

<%
                        }//for
%>

                    </select>

<%
                }else if(isStorageManager){
%>
                    담당 창고 (<%=storage_id%>번)
<%
                }
%>

            </td>
        </tr>

        <tr>
            <th>상품명</th>
            <td>
                <input type="text" name="keyword"
                       value="<%=HtmlUtil.escape(keyword)%>">
            </td>
        </tr>

        <tr>
            <th>입출고 유형</th>
            <td>

                <select name="io_type">

                    <option value="all"
                        <%="all".equals(io_type) ? "selected" : ""%>>
                        전체
                    </option>

                    <option value="IN"
                        <%="IN".equals(io_type) ? "selected" : ""%>>
                        입고
                    </option>

                    <option value="OUT"
                        <%="OUT".equals(io_type) ? "selected" : ""%>>
                        출고
                    </option>

                </select>

            </td>
        </tr>

    </table>

    <input type="submit" class="btn" value="검색">

    <input type="button" class="btn line" value="초기화"
           onclick="location.href='stockHistory.jsp'">

</form>

<p class="list-count">조회 결과 <strong><%=request.getAttribute("historyCount")%></strong>건</p>

<div class="list-table-wrap">
<table class="list-table">

    <tr>
        <th>이력 번호</th>
        <th>처리 일시</th>
        <th>창고명</th>
        <th>상품명</th>
        <th>입출고 유형</th>
        <th class="num-cell">수량 (켤레)</th>
        <th>발주 번호</th>
        <th>처리 담당자</th>
        <th>목적지</th>
        <th>처리 사유</th>
    </tr>

<%
    // 조회된 입출고 이력이 없는 경우
    if(lists.size() == 0){
%>

        <tr>
            <td colspan="10">조회된 입출고 이력이 없습니다</td>
        </tr>

<%
    }else{

        for(StockIOBean sb : lists){
%>

        <tr>

            <td><%=sb.getIo_id()%></td>

            <td><%=DateUtil.dateTime(sb.getCreated_at())%></td>

            <td><span class="<%=isAdmin ? "storage-label " + StorageUtil.colorClass(sb.getStorage_id()) : ""%>"><%=HtmlUtil.escape(StorageUtil.label(sb.getStorage_name(), sb.getStorage_id()))%></span></td>

            <td><%=HtmlUtil.escape(sb.getProduct_name())%></td>

            <td>

<%
                if("IN".equals(sb.getIo_type())){
%>

                    <span class="badge shipping">입고</span>

<%
                }else{
%>

                    <span class="badge stock-out">출고</span>

<%
                }
%>

            </td>

            <td class="num-cell"><%=String.format("%,d", sb.getQuantity())%></td>

            <td>
                <%=sb.getPo_id() == null
                    ? "-" : sb.getPo_id()%>
            </td>

            <td><%=HtmlUtil.escape(sb.getUser_id())%></td>

            <td>
                <%=sb.getDestination() == null
                    ? "-" : HtmlUtil.escape(sb.getDestination())%>
            </td>

            <td>
                <%=sb.getReason() == null
                    ? "-" : HtmlUtil.escape(sb.getReason())%>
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
