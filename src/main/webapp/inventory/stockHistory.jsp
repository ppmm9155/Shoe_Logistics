<%@page import="common.AuthCheck"%>
<%@page import="user.dao.StorageManagerDAO"%>
<%@page import="user.bean.StorageManagerBean"%>
<%@page import="inventory.dao.StockIODAO"%>
<%@page import="inventory.bean.StockIOBean"%>
<%@page import="java.util.ArrayList"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%

    request.setCharacterEncoding("UTF-8");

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

    // 검색 조건 및 DAO 호출 추가 예정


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

    request.setAttribute("pageTitle", "물류 이력관리");

%>

<%@ include file="/common/top.jsp" %>

<h2>물류 이력관리</h2>

<!-- 검색 폼 및 이력 목록 출력 -->

<%@ include file="/common/bottom.jsp" %>