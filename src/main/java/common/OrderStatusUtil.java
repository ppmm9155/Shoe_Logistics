package common;

public class OrderStatusUtil {

    public static String getStatusName(String status) {

        if(status == null){
            return "-";
        }

        switch(status){

            case "REQUESTED": return "승인 대기";
            case "APPROVED": return "승인 완료";
            case "PREPARING": return "배송 준비 중";
            case "SHIPPED": return "배송 중";
            case "RECEIVED": return "입고 완료";
            case "REJECTED": return "발주 반려";
            case "CANCELLED": return "발주 취소";

            default: return status;
        }
    }//getStatusName

    // 발주 상태별 색상
    public static String getStatusClass(String status) {

        if(status == null){
            return "";
        }

        switch(status){
            case "REQUESTED": return "wait";
            case "APPROVED": return "approved";
            case "PREPARING": return "preparing";
            case "SHIPPED": return "shipping";
            case "RECEIVED": return "ok";
            case "REJECTED": return "no";
            case "CANCELLED": return "cancelled";
            default: return "";
        }
    }//getStatusClass
}