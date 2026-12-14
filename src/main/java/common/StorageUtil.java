package common;

// 창고 번호 기준으로 이름과 색상 표시
public class StorageUtil {

    private StorageUtil() {
    }

    public static String label(String name, long storage_id) {
        if(storage_id <= 0) return name == null ? "-" : name;
        return (name == null || name.isBlank() ? "창고" : name) + " (#" + storage_id + ")";
    }

    public static String colorClass(long storage_id) {
        if(storage_id <= 0) return "storage-unknown";
        return "storage-color-" + ((storage_id - 1) % 6 + 1);
    }
}
