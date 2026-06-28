package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        // 1. Lấy session hiện tại (không tạo mới)
        HttpSession session = req.getSession(false); 
        
        // 2. Nếu session tồn tại, hủy bỏ nó (log out)
        if (session != null) {
            session.invalidate();
        }
        
        // 3. Chuyển hướng người dùng về trang đăng nhập
        resp.sendRedirect(req.getContextPath() + "/login"); 
    }

    // Khuyến nghị: Xử lý cả yêu cầu POST bằng cách chuyển sang logic của doGet
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }
}