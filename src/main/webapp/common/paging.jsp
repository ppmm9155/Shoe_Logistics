<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="common.Paging"%>
<%@ page import="common.HtmlUtil"%>
<%
    Paging paging = (Paging) request.getAttribute("paging");
    if(paging != null && paging.getPageCount() > 0){
%>
<nav class="pagination" aria-label="페이지 이동">
    <% if(paging.getStartPage() > 1){ %>
        <a class="btn line" href="<%=HtmlUtil.escape(paging.getPageUrl(request.getRequestURI(), request.getParameterMap(), paging.getStartPage() - 1))%>">이전</a>
    <% } %>
    <% for(int i = paging.getStartPage(); i <= paging.getEndPage(); i++){ %>
        <% if(i == paging.getCurrentPage()){ %>
            <span class="btn" aria-current="page"><%=i%></span>
        <% }else{ %>
            <a class="btn line" href="<%=HtmlUtil.escape(paging.getPageUrl(request.getRequestURI(), request.getParameterMap(), i))%>"><%=i%></a>
        <% } %>
    <% } %>
    <% if(paging.getEndPage() < paging.getPageCount()){ %>
        <a class="btn line" href="<%=HtmlUtil.escape(paging.getPageUrl(request.getRequestURI(), request.getParameterMap(), paging.getEndPage() + 1))%>">다음</a>
    <% } %>
</nav>
<% } %>
