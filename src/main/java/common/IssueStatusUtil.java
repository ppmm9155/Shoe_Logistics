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
}