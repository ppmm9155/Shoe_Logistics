<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="common.Paging"%>
<%@ page import="common.HtmlUtil"%>

<%
    Paging paging = (Paging) request.getAttribute("paging");

    if(paging != null && paging.getPageCount() > 0){

        int currentPage = paging.getCurrentPage();
        int pageCount = paging.getPageCount();
        int startPage = paging.getStartPage();
        int endPage = paging.getEndPage();

        String pagePath = request.getRequestURI();
%>

<div class="pagination">

    <%-- 처음 및 이전 페이지 --%>
    <% if(currentPage > 1){ %>

        <a class="page-btn"
           title="처음"
           href="<%=HtmlUtil.escape(paging.getPageUrl(pagePath, request.getParameterMap(), 1))%>">
            &laquo;
        </a>

        <a class="page-btn"
           title="이전"
           href="<%=HtmlUtil.escape(paging.getPageUrl(pagePath, request.getParameterMap(), currentPage - 1))%>">
            &lsaquo;
        </a>

    <% }else{ %>

        <span class="page-btn disabled">&laquo;</span>
        <span class="page-btn disabled">&lsaquo;</span>

    <% } %>

    <%-- 페이지 번호 --%>
    <% for(int i = startPage; i <= endPage; i++){ %>

        <% if(i == currentPage){ %>

            <span class="page-btn active" aria-current="page">
                <%=i%>
            </span>

        <% }else{ %>

            <a class="page-btn"
               href="<%=HtmlUtil.escape(paging.getPageUrl(pagePath, request.getParameterMap(), i))%>">
                <%=i%>
            </a>

        <% } %>

    <% } %>

    <%-- 다음 및 마지막 페이지 --%>
    <% if(currentPage < pageCount){ %>

        <a class="page-btn"
           title="다음"
           href="<%=HtmlUtil.escape(paging.getPageUrl(pagePath, request.getParameterMap(), currentPage + 1))%>">
            &rsaquo;
        </a>

        <a class="page-btn"
           title="마지막"
           href="<%=HtmlUtil.escape(paging.getPageUrl(pagePath, request.getParameterMap(), pageCount))%>">
            &raquo;
        </a>

    <% }else{ %>

        <span class="page-btn disabled">&rsaquo;</span>
        <span class="page-btn disabled">&raquo;</span>

    <% } %>

</div>

<% } %>