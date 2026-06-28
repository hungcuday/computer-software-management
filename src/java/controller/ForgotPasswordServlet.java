package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {

    // Danh sách thông báo để admin xem ở trang /admin/users
    private static final List<String> notifications = new ArrayList<>();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/forgot_password.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        String username = req.getParameter("username");
        String email    = req.getParameter("email");

        if (isBlank(username) || isBlank(email)) {
            req.getSession().setAttribute("err", "Vui lòng nhập đầy đủ thông tin!");
            resp.sendRedirect(req.getContextPath() + "/forgot-password");
            return;
        }

        synchronized (notifications) {
            String msg = "Yêu cầu reset mật khẩu từ: <b>" + escape(username) + "</b> (" + escape(email) + ")";
            notifications.add(msg);
        }

        req.getSession().setAttribute("msg",
            "Đã gửi yêu cầu đến quản trị viên. Vui lòng chờ admin reset mật khẩu!");
        resp.sendRedirect(req.getContextPath() + "/forgot-password");
    }

    // === Cho trang admin lấy danh sách thông báo ===
    public static List<String> getNotifications() {
        synchronized (notifications) {
            return new ArrayList<>(notifications);
        }
    }

    // === Cho trang admin xóa danh sách sau khi xử lý ===
    public static void clearNotifications() {
        synchronized (notifications) {
            notifications.clear();
        }
    }

    private static boolean isBlank(String s) { return s == null || s.trim().isEmpty(); }

    private static String escape(String s) {
        return s == null ? "" : s.replace("<","&lt;").replace(">","&gt;");
    }
}
