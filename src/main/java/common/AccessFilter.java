package common;

import java.io.IOException;
import java.util.Set;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import user.bean.UserBean;
import user.dao.UserDAO;

public class AccessFilter implements Filter {

    private static final Set<String> PUBLIC_PAGES = Set.of(
            "/user/login.jsp", "/user/loginPro.jsp", "/user/logout.jsp",
            "/user/register.jsp", "/user/registerPro.jsp");

    // 업무 요청마다 세션과 현재 계정·소속을 확인한다.
    @Override
    public void doFilter(ServletRequest servletRequest, ServletResponse servletResponse,
                         FilterChain chain) throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) servletRequest;
        HttpServletResponse response = (HttpServletResponse) servletResponse;

        if (PUBLIC_PAGES.contains(request.getServletPath())) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = request.getSession(false);
        String user_id = session == null ? null : (String) session.getAttribute("user_id");
        if (user_id == null || user_id.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/user/login.jsp");
            return;
        }

        UserBean ub = UserDAO.getInstance().getActiveUser(user_id);
        Integer permission = (Integer) session.getAttribute("permission");
        if (ub == null || permission == null || permission != ub.getPermission()) {
            session.invalidate();
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        // 각 JSP와 DAO에서 기능 권한, 대상 소속, 업무 상태를 검사한다.
        chain.doFilter(request, response);
    } //doFilter
}
