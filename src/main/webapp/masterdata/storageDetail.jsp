<%@page import="common.DateUtil"%>
<%@ page import="common.StorageUtil" %>
<%@page import="common.AuthCheck"%>
<%@page import="common.HtmlUtil"%>
<%@page import="inventory.bean.InventoryBean"%>
<%@page import="inventory.dao.InventoryDAO"%>
<%@page import="java.util.ArrayList"%>
<%@page import="masterdata.bean.StorageBean"%>
<%@page import="masterdata.dao.StorageDAO"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
	// 상세 조회 전에 로그인과 관리자 권한 확인
	String loginUserId = (String) session.getAttribute("user_id");
	if (loginUserId == null || loginUserId.isBlank()) {
		response.sendRedirect(request.getContextPath() + "/user/login.jsp");
		return;
	}
	if (!AuthCheck.hasPermission(loginUserId, 1)) {
		response.sendError(403);
		return;
	}

	long storageId;
	try {
		storageId = Long.parseLong(request.getParameter("storage_id"));
	} catch (NumberFormatException e) {
		response.sendError(400);
		return;
	}
	if (storageId <= 0) {
		response.sendError(400);
		return;
	}

	// 전달받은 창고 번호로 DB에서 창고 정보 조회
	StorageBean storage = StorageDAO.getInstance().getStorage(storageId);
	if (storage == null) {
		response.sendError(404);
		return;
	}

	String storage_id = Long.toString(storageId);

	StorageManagerDAO smanager = StorageManagerDAO.getInstance();
	String managers = smanager.getStorageManagerByStorage_id(storage_id);

	InventoryDAO invendao = InventoryDAO.getInstance();
	ArrayList<InventoryBean> lists = invendao.selectInvenByStorage(storage_id);

%>
<%@ include file="/common/top.jsp" %>
<div class="detail-container">
<h2><%=HtmlUtil.escape(StorageUtil.label(storage.getStorage_name(), storage.getStorage_id()))%> 상세보기</h2>

<section class="detail-section">
<table class="detail-table" border="1">
    <tr>
        <th>창고 번호</th>
        <td><%=storage.getStorage_id()%></td>
    </tr>

    <tr>
        <th>창고 이름</th>
        <td><%=HtmlUtil.escape(StorageUtil.label(storage.getStorage_name(), storage.getStorage_id()))%></td>
    </tr>

    <tr>
        <th>주소</th>
        <td><%=HtmlUtil.escape(storage.getAddress())%></td>
    </tr>

    <tr>
        <th>전화번호</th>
        <td><%=HtmlUtil.escape(storage.getPhone())%></td>
    </tr>

    <tr>
        <th>운영 상태</th>
        <td>
            <span class="badge <%="Y".equals(storage.getStatus()) ? "ok" : "no"%>"><%="Y".equals(storage.getStatus()) ? "운영 중" : "운영 중지"%></span>
        </td>
    </tr>
</table>

<div class="detail-footer">

    <% if("Y".equals(storage.getStatus())) { %>

        <a href="storageForm.jsp?mode=update&storage_id=<%=storage.getStorage_id()%>"
           class="btn">
            창고 수정
        </a>

        <form method="post"
              action="storageDeactivatePro.jsp"
              onsubmit="return confirm('정말 이 창고를 비활성화하시겠습니까?');">

            <input type="hidden"
                   name="storage_id"
                   value="<%=storage.getStorage_id()%>">

            <button type="submit" class="btn danger">
                창고 비활성화
            </button>
        </form>
    <% } else { %>
        <p>비활성화된 창고입니다. 신규 업무를 진행할 수 없습니다.</p>

        <% if("N".equals(storage.getStatus())){ %>
            <form method="post"
                  action="storageActivatePro.jsp"
                  onsubmit="return confirm('이 창고의 운영을 재개하시겠습니까?');">

                <input type="hidden"
                       name="storage_id"
                       value="<%=storage.getStorage_id()%>">

                <button type="submit" class="btn">운영 재개</button>
            </form>
        <% } %>
    <% } %>
    <a href="storageList.jsp" class="btn line">
        목록으로
    </a>
</div>

</section>
<section class="detail-section">
<h3>창고 재고 정보</h3>
<form name="storage_detail">
	<table class="detail-history" border="1">
		<tr>
			<td>창고 담당자</td>
			<td colspan="4"><%=HtmlUtil.escape(managers)%></td>
		</tr>

		<tr>
			<th>상품번호</th>
			<th>상품명</th>
			<th class="num-cell">재고수량 (켤레)</th>
			<th class="num-cell">안전재고 (켤레)</th>
			<th>최종수정일</th>
		</tr>

	<%
		if (lists.size() == 0) {
	%>
		<tr>
			<td colspan="5" align="center">등록된 재고가 없습니다.</td>
		</tr>
	<%
		} else {
			for (InventoryBean invenbean : lists) {
			    boolean lowStock =
			        invenbean.getQuantity() < invenbean.getSafety_stock();
			%>
			<tr>
			    <td><%=invenbean.getProduct_id()%></td>
			    <td><%=HtmlUtil.escape(invenbean.getProduct_name())%></td>
			    <td class="num-cell" <%= lowStock ? "style='color:red; font-weight:bold;'" : "" %>>
			        <%=String.format("%,d", invenbean.getQuantity())%>
			    </td>
		<td class="num-cell"><%=String.format("%,d", invenbean.getSafety_stock())%></td>
		<td>
			<%=DateUtil.dateTime(invenbean.getUpdated_at())%>
		</td>
	</tr>
	<%
			}
		}
	%>
	</table>
</form>
</section>
</div>
<%@ include file="/common/bottom.jsp" %>