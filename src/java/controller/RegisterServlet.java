package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.regex.Pattern;
import model.UserModel; // đảm bảo class này implements AutoCloseable

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private static final Pattern EMAIL_PATTERN = Pattern.compile(
        "^[A-Z0-9._%+-]+@[A-Z0-9.-]+\\.[A-Z]{2,6}$",
        Pattern.CASE_INSENSITIVE
    );

    private static final int MIN_PASSWORD_LENGTH = 6;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String username = trim(req.getParameter("username"));
        String password = nvl(req.getParameter("password"));
        String confirm  = nvl(req.getParameter("confirm"));
        String email    = trim(req.getParameter("email"));
        String fullName = trim(req.getParameter("fullName"));

        String errorMsg = null;

        // --- 1) Validation ---
        if (fullName.isBlank()) {
            errorMsg = "Vui lòng nhập họ tên của bạn.";
        } else if (email.isBlank() || !EMAIL_PATTERN.matcher(email).matches()) {
            errorMsg = "Địa chỉ Email không hợp lệ hoặc bị trống.";
        } else if (username.isBlank()) {
            errorMsg = "Username không được để trống.";
        } else if (password.isBlank()) {
            errorMsg = "Mật khẩu không được để trống.";
        } else if (password.length() < MIN_PASSWORD_LENGTH) {
            errorMsg = "Mật khẩu phải có ít nhất " + MIN_PASSWORD_LENGTH + " ký tự.";
        } else if (!password.equals(confirm)) {
            errorMsg = "Xác nhận mật khẩu không khớp.";
        }

        if (errorMsg != null) {
            forwardWithError(req, resp, errorMsg, fullName, email, username);
            return;
        }

        // --- 2) DB logic ---
        try (UserModel dao = new UserModel()) {

            if (dao.existsUsername(username)) {
                errorMsg = "Username \"" + username + "\" đã tồn tại. Vui lòng chọn username khác.";
                forwardWithError(req, resp, errorMsg, fullName, email, username);
                return;
            }

            // Giả định: create() tự hash mật khẩu và insert DB
            boolean ok = dao.create(username, password, email, fullName);

            if (!ok) {
                errorMsg = "Đăng ký thất bại. Đã xảy ra lỗi khi tạo tài khoản.";
                forwardWithError(req, resp, errorMsg, fullName, email, username);
                return;
            }

            // --- 3) Thành công -> flash + redirect sang /login ---
            HttpSession session = req.getSession();
            session.setAttribute("flash_success", "Đăng ký thành công. Mời bạn đăng nhập.");
            resp.sendRedirect(req.getContextPath() + "/login");

        } catch (Exception e) {
            e.printStackTrace();
            errorMsg = "Đã xảy ra lỗi hệ thống (Database Error). Vui lòng thử lại sau.";
            forwardWithError(req, resp, errorMsg, fullName, email, username);
        }
    }

    // Forward lỗi về register.jsp + giữ lại input
    private void forwardWithError(HttpServletRequest req, HttpServletResponse resp, String error,
                                  String fullName, String email, String username)
            throws ServletException, IOException {
        req.setAttribute("error", error);
        req.setAttribute("oldFullName", fullName);
        req.setAttribute("oldEmail", email);
        req.setAttribute("oldUsername", username);
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    // Helpers
    private static String nvl(String s) { return s == null ? "" : s; }
    private static String trim(String s) { return s == null ? "" : s.trim(); }
}
