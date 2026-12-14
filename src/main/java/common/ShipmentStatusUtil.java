package common;

// 배송 상태별 표시
public class ShipmentStatusUtil {

    private ShipmentStatusUtil() {
    }

    public static String getStatusName(String status) {

        if(status == null){
            return "-";
        }

        switch(status){
            case "READY": return "출고 대기";
            case "SHIPPING": return "배송 중";
            case "DELIVERED": return "배송 완료";
            case "PROBLEM": return "배송 문제";
            case "CANCELLED": return "취소";
            default: return status;
        }
    }//getStatusName

    public static String getStatusClass(String status) {

        if(status == null){
            return "";
        }

        switch(status){
            case "READY": return "wait";
            case "SHIPPING": return "shipping";
            case "DELIVERED": return "ok";
            case "PROBLEM": return "no";
            case "CANCELLED": return "cancelled";
            default: return "";
        }
    }//getStatusClass
}
