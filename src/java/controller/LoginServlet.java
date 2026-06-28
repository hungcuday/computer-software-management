package controller;

import Entity.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import model.UserModel;
import java.sql.SQLException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private static final int ADMIN_ROLE = 1;

    // Khi GET: hiển thị trang login (hoặc redirect nếu đã đăng nhập)
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser != null) {
            // ✅ Đã đăng nhập rồi, chuyển hướng đến đúng nơi
            if (currentUser.getRole() == ADMIN_ROLE) {
                resp.sendRedirect(req.getContextPath() + "/dashboard");
            } else {
                resp.sendRedirect(req.getContextPath() + "/products");
            }
            return;
        }

        // ✅ Chưa đăng nhập → hiển thị form login
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    // Khi POST: xử lý đăng nhập
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String username = req.getParameter("username");
        String password = req.getParameter("password");

        try (UserModel dao = new UserModel()) {
            // ✅ Gọi hàm kiểm tra tài khoản
            User user = (User) dao.authenticate(username, password);

            if (user == null) {
                // Sai tài khoản hoặc mật khẩu
                req.setAttribute("error", "Tên đăng nhập hoặc mật khẩu không đúng!");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }

            // ✅ Lưu thông tin người dùng vào session
            HttpSession session = req.getSession(true);
            session.setAttribute("currentUser", user);

            // ✅ Chuyển hướng đúng trang theo role
            if (user.getRole() == ADMIN_ROLE) {
                resp.sendRedirect(req.getContextPath() + "/dashboard");
            } else {
                resp.sendRedirect(req.getContextPath() + "/products");
            }

        } catch (SQLException e) {
            e.printStackTrace();
            req.setAttribute("error", "Lỗi cơ sở dữ liệu khi đăng nhập!");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Lỗi hệ thống không xác định!");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }
}
