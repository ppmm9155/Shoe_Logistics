package common;

import user.bean.UserBean;
import user.dao.UserDAO;

public class AuthCheck {
	
    public static boolean hasPermission(String user_id, int requiredPermission) {
        if (user_id == null || user_id.isBlank()) {
            return false;
        }

        UserDAO dao = UserDAO.getInstance();
        UserBean ub = dao.getUser(user_id);

        return ub != null
                && "Y".equals(ub.getStatus())
                && ub.getPermission() == requiredPermission;
    }
    
    
}