package controller;

import Entity.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import model.UserModel;

@WebServlet("/admin/users/edit")
public class UserEditServlet extends HttpServlet {

    private static final int ADMIN_ROLE = 1;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User adminUser = (User) req.getSession().getAttribute("currentUser");
        if (adminUser == null || adminUser.getRole() != ADMIN_ROLE) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String userIdParam = req.getParameter("id");
        if (userIdParam == null || userIdParam.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/admin/users");
            return;
        }
        
        int userId;
        try {
            // Kiểm tra NumberFormatException cho ID
            userId = Integer.parseInt(userIdParam);
        } catch (NumberFormatException e) {
            req.getSession().setAttribute("error", "ID người dùng không hợp lệ.");
            resp.sendRedirect(req.getContextPath() + "/admin/users");
            return;
        }

        try (UserModel dao = new UserModel()) {
            User userToEdit = dao.findById(userId);

            if (userToEdit != null) {
                req.setAttribute("userToEdit", userToEdit);
                // Đảm bảo đường dẫn này khớp với cấu trúc thư mục thực tế của bạn
              req.getRequestDispatcher("/user_edit.jsp").forward(req, resp);
            } else {
                req.getSession().setAttribute("error", "Không tìm thấy người dùng này.");
                resp.sendRedirect(req.getContextPath() + "/admin/users");
            }
        } catch (Exception e) {
            req.getSession().setAttribute("error", "Lỗi hệ thống khi tải dữ liệu người dùng.");
            resp.sendRedirect(req.getContextPath() + "/admin/users");
            e.printStackTrace();
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        User adminUser = (User) req.getSession().getAttribute("currentUser");
        if (adminUser == null || adminUser.getRole() != ADMIN_ROLE) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String errorMsg = null;
        int userId = 0;
        int role = 0;
        
        // Lấy dữ liệu thô
        String userIdParam = req.getParameter("userId");
        String roleParam = req.getParameter("role");
        String username = req.getParameter("username");
        String fullName = req.getParameter("fullName");
        String email = req.getParameter("email");

        // 1. Validate kiểu số (userId, role)
        try {
            userId = Integer.parseInt(userIdParam);
            role = Integer.parseInt(roleParam);
        } catch (NumberFormatException e) {
            errorMsg = "ID người dùng hoặc Vai trò phải là số hợp lệ.";
        }

        // 2. Validate kiểu chuỗi (không được trống)
        if (errorMsg == null && (username == null || username.trim().isEmpty() || 
                                fullName == null || fullName.trim().isEmpty() || 
                                email == null || email.trim().isEmpty())) {
            errorMsg = "Tên đăng nhập, Họ tên và Email không được để trống.";
        }
        
        // 3. Kiểm tra vai trò hợp lệ (chỉ cho phép 0 hoặc 1)
        if (errorMsg == null && (role != 0 && role != 1)) {
            errorMsg = "Giá trị Vai trò không hợp lệ.";
        }
        
        // Nếu có lỗi, chuyển hướng và kết thúc
        if (errorMsg != null) {
            req.getSession().setAttribute("error", errorMsg);
            resp.sendRedirect(req.getContextPath() + "/admin/users");
            return;
        }

        try (UserModel dao = new UserModel()) {
            User userUpdate = new User();
            userUpdate.setUserId(userId);
            userUpdate.setUsername(username.trim()); // Dùng trim()
            userUpdate.setFullName(fullName.trim()); // Dùng trim()
            userUpdate.setEmail(email.trim()); // Dùng trim()
            userUpdate.setRole(role);

            boolean success = dao.update(userUpdate);
            
            if (success) {
                req.getSession().setAttribute("message",
                        "Cập nhật tài khoản '" + userUpdate.getUsername() + "' thành công.");
            } else {
                // Giả định rằng UserModel.update trả về false khi có lỗi DB (ví dụ: trùng username/email)
                req.getSession().setAttribute("error",
                        "Không thể cập nhật người dùng. Có thể Tên đăng nhập hoặc Email đã tồn tại.");
            }
            resp.sendRedirect(req.getContextPath() + "/admin/users");
            
        } catch (Exception e) {
            req.getSession().setAttribute("error", "Lỗi hệ thống khi cập nhật dữ liệu.");
            resp.sendRedirect(req.getContextPath() + "/admin/users");
            e.printStackTrace();
        }
    }
}