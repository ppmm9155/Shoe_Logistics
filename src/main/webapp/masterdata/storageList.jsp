<%@page import="masterdata.bean.StorageBean"%>
<%@page import="java.util.ArrayList"%>
<%@page import="masterdata.dao.StorageDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    
<%
	StorageDAO storagedao = StorageDAO.getInstance();

	ArrayList<StorageBean> lists = storagedao.selectStorageDAO();
%> 
<!--

로그인 구현되면 그걸 확인하는 코드를 넣어야함....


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
			<td><a href="storageDetail.jsp?storage_id=<%=bean.getStorage_id()%>&storage_name=<%=bean.getStorage_name()%>"><%=bean.getStorage_name() %></a></td>
			<td><%=bean.getAddress() %></td>
			<td><%=bean.getPhone() %></td>
			<td><%=bean.getStatus() %></td>
			
			</tr>
			<%
		}
	%>

</table>