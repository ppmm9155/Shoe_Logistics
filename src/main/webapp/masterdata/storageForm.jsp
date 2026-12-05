<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    
<!--


로그인 구현되면 그걸 확인하는 코드를 넣어야함....


창고 등록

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
 
<h2>창고 등록</h2>
 
<form name = "register_storage" action = "storageSavePro.jsp" method="post">
	<input type = "hidden" value = "1" name = "check">
	<table border = "1">
	
	<tr>
		<td>창고 이름</td>
		<td><input type = "text" name = "storage_name"></td>
	</tr>
	
	<tr>
		<td>창고 주소</td>
		<td><input type = "text" name = "address"></td>
	</tr>
	
	<tr>
		<td>창고 전화번호</td>
		<td><input type = "text" name = "phone1" size="3">-<input type = "text" name = "phone2" size = "4">-<input type = "text" name = "phone3" size = "4"></td>
	</tr>
	
	
		<tr>
			<td colspan = "2" align="center"><input type = "submit" value = "등록하기"></td>
		</tr>
	</table>

</form>