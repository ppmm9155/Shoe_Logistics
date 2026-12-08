<%@page import="common.AuthCheck"%>
<%@page import="common.HtmlUtil"%>
<%@page import="masterdata.bean.StorageBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="masterdata.dao.StorageDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	// 목록 조회 전에 로그인과 관리자 권한 확인
	String loginUserId = (String) session.getAttribute("user_id");
	if (loginUserId == null || loginUserId.isBlank()) {
		response.sendRedirect(request.getContextPath() + "/user/login.jsp");
		return;
	}
	if (!AuthCheck.hasPermission(loginUserId, 1)) {
		response.sendError(403);
		return;
	}

	StorageDAO storagedao = StorageDAO.getInstance();

	ArrayList<StorageBean> lists = storagedao.selectStorageDAO();
%> 
<%@ include file="/common/top.jsp" %> 

<h2>창고 목록</h2>
<div style="margin-bottom:15px;">
    <a href="storageForm.jsp?mode=insert" class="btn">
        + 창고 등록
    </a>
</div>
<!--

창고 조회

create table storage (
    storage_id number(10) primary key,
    storage_name varchar2(300) not null,
    address varchar2(750) not null,
    phone varchar2(20),
    status char(1) default 'Y' not null
        check (status in ('Y', 'N'))
); 창고 테이블 값

insert into storage values (storage_seq.nextval, '테스트 제1창고', '가상 창고 주소 A', '000-2000-0001', 'Y');
insert into storage values (storage_seq.nextval, '테스트 제2창고', '가상 창고 주소 B', '000-2000-0002', 'Y');
insert into storage values (storage_seq.nextval, '테스트 운영중지 창고', '가상 창고 주소 C', '000-2000-0003', 'N');
창고 insert 값
 -->
  
<table border = "1">


	<tr>
		<th>창고 번호</th>
		<th>창고 이름</th>
		<th>창고 주소</th>
		<th>창고 전화 번호</th>
		<th>창고 상태</th>
	</tr>
	<%
		for(StorageBean bean : lists) {
			%>
			
			<tr>
			
			<td><%=bean.getStorage_id() %></td>
			<td><a href="storageDetail.jsp?storage_id=<%=bean.getStorage_id()%>"><%=HtmlUtil.escape(bean.getStorage_name())%></a></td>
			<td><%=HtmlUtil.escape(bean.getAddress())%></td>
			<td><%=HtmlUtil.escape(bean.getPhone())%></td>
			<td><%=HtmlUtil.escape(bean.getStatus())%></td>
			
			</tr>
			<%
		}
	%>

</table>
<%@ include file="/common/bottom.jsp" %>