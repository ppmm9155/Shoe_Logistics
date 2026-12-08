<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>


<%
	//입고 검수
		
	//검수
	/*
	창고 관리자 (담당)
	발주 상품·창고·수량을 실제 도착 내용과 비교한다. 
	불일치 시 문제와 알림을 등록하고 입고를 보류한다. 부분 입고는 하지 않는다.
	관련 테이블: purchase_orders, shipments, order_issues, notifications
	
	*/
%>
<%@ include file="/common/top.jsp" %>

	receiptConfirmPro.jsp<br>

<%@ include file="/common/bottom.jsp" %>
