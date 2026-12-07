<%@page import="user.dao.InquiryDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="common.AuthCheck"%>
<%@ page import="user.bean.InquiryBean"%>
<%@ page import="user.dao.InquiryDAO"%> 

<%
	String msg = null;
	String url = null;

	String user_id = (String) session.getAttribute("user_id");
    // 로그인 및 문의사항 등록 권한 확인
    if (user_id == null || user_id.isBlank()) {

        msg = "로그인이 필요합니다.";
        url = "login.jsp";

    } else if (!AuthCheck.hasPermission(user_id, 2)
            && !AuthCheck.hasPermission(user_id, 3)) {

        msg = "문의사항을 등록할 권한이 없습니다.";
        url = "inquiryList.jsp";

    } else if (!"POST".equals(request.getMethod())) {

        msg = "등록 화면에서 다시 시도해 주세요.";
        url = "inquiryForm.jsp";

    } else {
        request.setCharacterEncoding("UTF-8");
    }
	
    String title = null;
    String content = null;	
    
    // 권한 검사를 통과한 요청의 입력값 확인
    if (msg == null) {

        title = request.getParameter("title");
        content = request.getParameter("content");

        if (title == null || title.isBlank()) {

            msg = "문의사항 제목을 입력해 주세요.";
            url = "inquiryForm.jsp";

        } else if (content == null || content.isBlank()) {

            msg = "문의사항 내용을 입력해 주세요.";
            url = "inquiryForm.jsp";

        }

    }
    
    // 모든 검사를 통과한 요청만 문의사항 등록
    if (msg == null) {

        InquiryBean ib = new InquiryBean();

        ib.setUser_id(user_id);
        ib.setTitle(title.trim());
        ib.setContent(content.trim());
        
        InquiryDAO indao = InquiryDAO.getInstance();

       	int cnt = indao.insertInquiry(ib);
	
        if (cnt == 1) {

            msg = "문의사항 등록에 성공했습니다.";
            url = "inquiryList.jsp";

        } else {

            msg = "문의사항 등록에 실패했습니다.";
            url = "inquiryForm.jsp";

        }
    }
%>

<script type="text/javascript">
    alert("<%=msg%>");
    location.href="<%=url%>";
</script>

