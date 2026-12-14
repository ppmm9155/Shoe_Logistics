<%@page import="common.AuthCheck"%>
<%@page import="user.dao.InquiryDAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    // 로그인 사용자
    String user_id = (String) session.getAttribute("user_id");
    String msg = null;
    String url = "inquiryList.jsp";
    long inquiry_id = 0;
    String answer = null;

    // POST 요청 및 로그인, 권한 검사
    if(!"POST".equals(request.getMethod())){
        response.setHeader("Allow", "POST");
        response.setStatus(405);
        msg = "잘못된 요청입니다.";
    }else if(user_id == null || user_id.isBlank()){
        msg = "로그인이 필요합니다.";
        url = "login.jsp";
    }else if(!AuthCheck.hasPermission(user_id, 1)){
        response.setStatus(403);
        msg = "관리자만 답변할 수 있습니다.";
    }

    // 문의 번호 유효성 검사
    if(msg == null){
        try{
            inquiry_id = Long.parseLong(request.getParameter("inquiry_id"));

            if(inquiry_id <= 0 || inquiry_id > 9_999_999_999L){
                msg = "문의사항 번호를 확인해 주세요.";
            }
        }catch(NumberFormatException e){
            msg = "문의사항 번호를 확인해 주세요.";
        }

        if(msg != null){
            response.setStatus(400);
        }
    }

    // 답변 내용 유효성 검사
    if(msg == null){
        answer = request.getParameter("answer");

        if(answer != null){
            answer = answer.strip();
        }

        if(!InquiryDAO.isValidAnswer(answer)){
            response.setStatus(400);
            msg = "답변 내용을 1000자 이내로 입력해 주세요.";
            url = "inquiryAnswer.jsp?inquiry_id=" + inquiry_id;
        }
    }

    // 문의사항 답변 등록 및 수정
    if(msg == null){
        InquiryDAO idao = InquiryDAO.getInstance();
        int cnt = idao.updateAnswer(inquiry_id, answer, user_id);

        if(cnt == 1){
            response.sendRedirect("inquiryDetail.jsp?inquiry_id=" + inquiry_id);
            return;
        }else if(cnt < 0){
            response.setStatus(500);
            msg = "답변을 저장할 수 없습니다.";
            url = "inquiryAnswer.jsp?inquiry_id=" + inquiry_id;
        }else{
            response.setStatus(409);
            msg = "답변을 등록하거나 수정할 수 없는 문의사항입니다.";
        }
    }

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
%>
