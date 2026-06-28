package controller;

import Entity.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.UserModel;

import java.io.IOException;
import java.util.List;

// ⬇️ Import thêm dòng này để lấy notifications
import controller.ForgotPasswordServlet;

@WebServlet("/admin/users")
public class UserListServlet extends HttpServlet {

    private static final int ADMIN_ROLE = 1;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Check đăng nhập + role
        User current = (User) req.getSession().getAttribute("currentUser");
        if (current == null || current.getRole() != ADMIN_ROLE) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try (UserModel dao = new UserModel()) {
            List<User> userList = dao.getAllUsers();
            req.setAttribute("userList", userList);

            // ⬇️ Thêm dòng này: đưa danh sách thông báo vào request để JSP đọc bằng JSTL
            req.setAttribute("fpNotis", ForgotPasswordServlet.getNotifications());

            req.getRequestDispatcher("/user_list.jsp").forward(req, resp);
        } catch (Exception e) {
            req.getSession().setAttribute("error", "Lỗi khi tải danh sách: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        User admin = (User) req.getSession().getAttribute("currentUser");
        if (admin == null || admin.getRole() != ADMIN_ROLE) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = req.getParameter("action");
        int userId = -1;
        try { userId = Integer.parseInt(req.getParameter("userId")); } catch (Exception ignore) {}

        if ("delete".equalsIgnoreCase(action) && userId > 0) {
            handleDelete(req, resp, userId);
        } else if ("reset".equalsIgnoreCase(action) && userId > 0) {
            handleReset(req, resp, userId);
        } else {
            req.getSession().setAttribute("error", "Hành động không hợp lệ hoặc thiếu ID.");
            resp.sendRedirect(req.getContextPath() + "/admin/users");
        }
    }

    private void handleDelete(HttpServletRequest req, HttpServletResponse resp, int userId) throws IOException {
        try (UserModel dao = new UserModel()) {
            User target = dao.findById(userId);
            if (target != null && target.getRole() == ADMIN_ROLE) {
                req.getSession().setAttribute("error", "Không thể xóa tài khoản ADMIN.");
            } else if (dao.delete(userId)) {
                req.getSession().setAttribute("message", "Đã xóa người dùng thành công.");
            } else {
                req.getSession().setAttribute("error", "Không thể xóa người dùng.");
            }
        } catch (Exception e) {
            req.getSession().setAttribute("error", "Lỗi khi xóa: " + e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/admin/users");
    }

    private void handleReset(HttpServletRequest req, HttpServletResponse resp, int userId) throws IOException {
        try (UserModel dao = new UserModel()) {
            User target = dao.findById(userId);
            if (target == null) {
                req.getSession().setAttribute("error", "Không tìm thấy người dùng.");
            } else if (target.getRole() == ADMIN_ROLE) {
                req.getSession().setAttribute("error", "Không thể reset mật khẩu tài khoản ADMIN.");
            } else {
                String tempPass = generateTempPassword(10);
                boolean ok = dao.updatePassword(userId, tempPass); // đã hash trong DAO
                if (ok) {
                    req.getSession().setAttribute("message",
                            "Đã reset mật khẩu cho <b>" + target.getUsername() +
                                    "</b>. Mật khẩu tạm: <b>" + tempPass + "</b>");
                } else {
                    req.getSession().setAttribute("error", "Không reset được mật khẩu.");
                }
            }
        } catch (Exception e) {
            req.getSession().setAttribute("error", "Lỗi hệ thống khi reset: " + e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/admin/users");
    }

    private static String generateTempPassword(int len) {
        String chars = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789@#$%";
        java.security.SecureRandom r = new java.security.SecureRandom();
        StringBuilder sb = new StringBuilder(len);
        for (int i = 0; i < len; i++) sb.append(chars.charAt(r.nextInt(chars.length())));
        return sb.toString();
    }
}
