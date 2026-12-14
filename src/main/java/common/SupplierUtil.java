package common;

// 공급업체 번호 기준으로 이름과 색상 표시
public class SupplierUtil {

    private SupplierUtil() {
    }

    public static String label(String name, long supply_id) {
        if(supply_id <= 0){
            return name == null ? "-" : name;
        }
        return (name == null || name.isBlank() ? "공급업체" : name) + " (#" + supply_id + ")";
    }//label

    public static String colorClass(long supply_id) {
        if(supply_id <= 0){
            return "supplier-unknown";
        }
        return "supplier-color-" + ((supply_id - 1) % 6 + 1);
    }//colorClass
}
