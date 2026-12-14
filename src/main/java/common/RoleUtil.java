package common;

// 사용자 권한별 표시
public class RoleUtil {

    private RoleUtil() {
    }

    public static String roleName(int permission) {
        switch(permission) {
            case 1: return "관리자";
            case 2: return "공급업체";
            case 3: return "창고 관리자";
            default: return "알 수 없음";
        }
    }

    public static String roleClass(int permission) {
        switch(permission) {
            case 1: return "role-admin";
            case 2: return "role-supplier";
            case 3: return "role-storage";
            default: return "role-unknown";
        }
    }
}
