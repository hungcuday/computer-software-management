package controller;

import controller.ForgotPasswordServlet;
import Entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/admin/clear-notify")
public class ClearNotifyServlet extends HttpServlet {

    private static final int ADMIN_ROLE = 1;

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User current = (User) req.getSession().getAttribute("currentUser");
        if (current == null || current.getRole() != ADMIN_ROLE) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        ForgotPasswordServlet.clearNotifications();
        req.getSession().setAttribute("message", "Đã xóa danh sách yêu cầu reset mật khẩu.");
        resp.sendRedirect(req.getContextPath() + "/admin/users");
    }
}
