package common;

// 업무 문제 유형·상태 한글 변환 (OrderStatusUtil과 같은 용도)
public class IssueStatusUtil {

	private IssueStatusUtil() {
	}

	// 유형 한글 변환
	public static String typeName(String type) {
		if (type == null) return "-";
		switch (type) {
			case "ORDER_PROBLEM":    return "발주 문제";
			case "DELIVERY_PROBLEM": return "배송 문제";
			case "DELIVERY_DELAY":   return "납품 지연";
			case "RECEIPT_MISMATCH": return "입고 불일치";
			default:                 return type;
		}
	}

	// 상태 한글 변환
	public static String statusName(String status) {
		if (status == null) return "-";
		switch (status) {
			case "OPEN":        return "접수";
			case "IN_PROGRESS": return "처리 중";
			case "RESOLVED":    return "해결";
			default:            return status;
		}
	}

	// 업무 문제 상태별 색상
	public static String statusClass(String status) {

		if(status == null){
			return "";
		}

		switch(status){
			case "OPEN": return "no";
			case "IN_PROGRESS": return "wait";
			case "RESOLVED": return "ok";
			default: return "";
		}
	}//statusClass

	// 유형별 처리 담당 안내
	public static String ownerName(String type) {
		if (type == null) return "-";
		switch (type) {
			case "ORDER_PROBLEM":    return "관리자 (발주 승인·반려·취소)";
			case "DELIVERY_PROBLEM": return "공급업체 (재배송) / 관리자 (배송 취소)";
			case "DELIVERY_DELAY":   return "관리자 (납품 일정 변경) / 공급업체 (배송 진행)";
			case "RECEIPT_MISMATCH": return "창고 관리자 (입고 확인) / 공급업체 (추가 발송)";
			default:                 return "-";
		}
	}
}