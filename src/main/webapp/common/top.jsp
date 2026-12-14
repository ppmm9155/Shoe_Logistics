<%@ page import="common.HtmlUtil" %>
<%@ page import="user.bean.UserBean" %>
<%@ page import="user.dao.UserDAO" %>
<%@ page import="shipment.dao.NotificationDAO" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%--
    로그인 후 사용하는 공통 화면입니다.
    login.jsp에는 포함하지 않습니다.
    화면 JSP의 로그인·권한 검사와 DAO 조회 다음에 정적 include로 사용합니다.
    상단: <%@ include file="/common/top.jsp" %>
    본문을 작성한 다음 하단: <%@ include file="/common/bottom.jsp" %>
    화면 제목은 include 전에 request.setAttribute("pageTitle", "제목")로 지정합니다.
    각 기능의 AuthCheck 검사는 해당 화면 JSP에서 유지합니다.
--%>

<%
    String layoutContextPath = request.getContextPath();
    String layoutUserId = (String) session.getAttribute("user_id");

    if (layoutUserId == null || layoutUserId.isBlank()) {
        response.sendRedirect(layoutContextPath + "/user/login.jsp");
        return;
    }

    UserBean layoutUser = UserDAO.getInstance().getUser(layoutUserId);

    if (layoutUser == null || !"Y".equals(layoutUser.getStatus())
            || layoutUser.getPermission() < 1
            || layoutUser.getPermission() > 3) {
        response.sendError(403);
        return;
    }

    int layoutPermission = layoutUser.getPermission();
    
    int layoutUnread = NotificationDAO.getInstance().countUnread(layoutUserId);

    String layoutRoleName;

    if (layoutPermission == 1) {
        layoutRoleName = "관리자";
    } else if (layoutPermission == 2) {
        layoutRoleName = "공급업체";
    } else {
        layoutRoleName = "창고 관리자";
    }

    Object layoutTitleValue = request.getAttribute("pageTitle");

    String layoutPageTitle = layoutTitleValue == null
            ? "창고·공급 관리 시스템" : layoutTitleValue.toString();
%>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">

<title><%= HtmlUtil.escape(layoutPageTitle) %></title>

<link rel="stylesheet"
    href="<%= HtmlUtil.escape(layoutContextPath + "/assets/css/style.css") %>">
</head>

<body>

<a class="skip-link" href="#content">본문으로 바로가기</a>

<section id="main" class="screen active">

    <header>

        <div class="header-brand">

            <button type="button" id="menuToggle" class="menu-toggle"
                aria-controls="sideMenu" aria-expanded="false">메뉴</button>

            <a class="logo"
                href="<%= HtmlUtil.escape(layoutContextPath + "/common/dashboard.jsp") %>">
                창고·공급 관리 시스템
            </a>

        </div>

        <div class="user">

            <span>
                <%= HtmlUtil.escape(layoutUser.getUser_id()) %> 님
                (<%= layoutRoleName %>)
            </span>

            <form method="post"
                action="<%= HtmlUtil.escape(layoutContextPath + "/user/logout.jsp") %>">

                <button type="submit" class="btn-logout">로그아웃</button>

            </form>

        </div>

    </header>

    <div class="layout">

        <nav class="side" id="sideMenu" aria-label="주요 메뉴">
            <div class="role"><%= layoutRoleName %> 메뉴</div>
            <a href="<%= HtmlUtil.escape(layoutContextPath + "/common/dashboard.jsp") %>">
                홈
                </a>
            <a href="<%= HtmlUtil.escape(layoutContextPath + "/shipment/issueList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/shipment/issue") %>">
                업무 문제 / 알림<% if (layoutUnread > 0) { %> <span class="nav-unread"><%= layoutUnread %></span><% } %>
                </a>
            <%-- 개인 알림 목록은 업무 문제 / 알림 화면에서 연결 --%>
            <% if (layoutPermission == 1) { %>

                <div class="nav-group-title">기준정보 관리</div>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/masterdata/supplierList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/masterdata/supplier") %>">
                공급업체 관리
                </a>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/masterdata/storageList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/masterdata/storage") %>">
                창고업체 관리
                </a>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/masterdata/productList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/masterdata/product") %>">
                신발 상품 관리
                </a>

                <div class="nav-group-title">물류 업무</div>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/purchase/orderList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/purchase/order") %>">
                발주 관리
                </a>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/shipment/shipmentList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/shipment/shipment") %>">
                배송 관리
                </a>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/inventory/receiptList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/inventory/receipt") %>">
                입고조회
                </a>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/inventory/inventoryList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/inventory/inventory") %>">
                재고관리
                </a>

                <div class="nav-group-title">이력 및 통계</div>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/inventory/stockHistory.jsp") %>">
                물류 이력관리
                </a>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/inventory/statistics.jsp") %>">
                물류 통계
                </a>

                <div class="nav-group-title">시스템 관리</div>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/user/userList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/user/user") %>">
                사용자 관리
                </a>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/user/roleList.jsp") %>">
                권한 변경
                </a>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/user/logList.jsp") %>">
                사용자 활동 기록
                </a>
            <% } else if (layoutPermission == 2) { %>

                <div class="nav-group-title">기준정보 관리</div>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/masterdata/productList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/masterdata/product") %>">
                상품 관리
                </a>

                <div class="nav-group-title">물류 업무</div>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/purchase/orderList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/purchase/order") %>">
                발주 관리
                </a>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/shipment/shipmentList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/shipment/shipment") %>">
                배송 관리
                </a>
            <% } else { %>

                <div class="nav-group-title">기준정보 조회</div>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/masterdata/productList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/masterdata/product") %>">
                상품조회
                </a>

                <div class="nav-group-title">물류 업무</div>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/purchase/orderList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/purchase/order") %>">
                발주 관리
                </a>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/inventory/receiptList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/inventory/receipt") %>">
                입고관리
                </a>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/inventory/outboundForm.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/inventory/outbound") %>">
                출고관리
                </a>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/inventory/inventoryList.jsp") %>"
                data-nav-prefix="<%= HtmlUtil.escape(layoutContextPath + "/inventory/inventory") %>">
                재고관리
                </a>

                <div class="nav-group-title">이력 및 통계</div>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/inventory/stockHistory.jsp") %>">
                물류 이력
                </a>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/inventory/statistics.jsp") %>">
                물류 통계
                </a>
            <% } %>

                <div class="nav-group-title">기타</div>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/user/inquiryList.jsp") %>">
                문의사항
                </a>
                <a href="<%= HtmlUtil.escape(layoutContextPath + "/user/myInfo.jsp") %>">
                내 정보
                </a>
        </nav>

        <main id="content" tabindex="-1">