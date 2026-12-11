package common;

public class ActivityLogUtil {

    // 활동 유형 한글 변환
    public static String getActionName(String action) {

        if(action == null) return "-";

        switch(action) {

            case "LOGIN": return "로그인";
            case "LOGOUT": return "로그아웃";

            case "USER_CREATE": return "사용자 등록";
            case "USER_UPDATE": return "사용자 정보 수정";
            case "USER_ROLE_UPDATE": return "권한 변경";
            case "USER_ACTIVATE": return "계정 활성화";
            case "USER_DEACTIVATE": return "계정 비활성화";

            case "ORDER_REQUEST": return "발주 요청";
            case "APPROVE": return "발주 승인";
            case "REJECT": return "발주 반려";
            case "CANCEL": return "발주 취소";

            case "SHIP": return "배송 처리";
            case "RECEIVE": return "입고 처리";
            case "STOCK_IN": return "입고 처리";
            case "STOCK_OUT": return "출고 처리";

            case "RESOLVE": return "업무 문제 해결";

            default: return action;
        }
    }
}