package common;

import user.bean.UserBean;
import user.dao.UserDAO;
/**
 * 사용자의 계정 상태 및 권한을 검증하는 공통 유틸리티 클래스
 */
public class AuthCheck {
	/**
     * 특정 사용자가 요구되는 권한을 가지고 있는지 확인합니다.
     *
     * @param user_id            검증할 사용자 아이디
     * @param requiredPermission 필요한 권한 레벨 (예: 관리자 1 ,)
     * @return 유효한 활성 계정이면서 요구 권한과 일치하면 true, 그 외에는 false
     */
    public static boolean hasPermission(String user_id, int requiredPermission) {
    	//아이디 값이 비어있거나 싱글톤 처럼 null인 경우 즉시 권한 없음 처리
        if (user_id == null || user_id.isBlank()) {
            return false;
        }
        //DB에서 해당 아이디의 사용자 정보 조회
        UserDAO dao = UserDAO.getInstance();
        UserBean ub = dao.getUser(user_id);
        
        //3가지 조건을 모두 만족해야 권한 통과
        //존재하는 회원인 경우 (ub != null)
        //계정 상태가 활성('Y')인 경우 (탈퇴혹은 계약만료한 계정 차단)
        //회원의 권한 등급이 요구 권한과 정확히 일치하는지
        return ub != null
                && "Y".equals(ub.getStatus())
                && ub.getPermission() == requiredPermission;
    }
    
    
}