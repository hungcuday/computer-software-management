package controller;

import Entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/admin")
public class AdminServlet extends HttpServlet {
    
    // Định nghĩa hằng số cho Role Quản trị viên
    private static final int ADMIN_ROLE = 1; 

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        // 1. Lấy session hiện tại
        HttpSession session = req.getSession(false); 
        User user = null;
        if (session != null) {
            // ĐÃ SỬA: Đồng bộ hóa khóa Session từ "user" thành "currentUser"
            user = (User) session.getAttribute("currentUser");
        }

        // 2. Kiểm tra Authentication (Đã đăng nhập chưa)
        if (user == null) {
            // Chưa đăng nhập, chuyển hướng đến trang login
            req.setAttribute("authError", "Vui lòng đăng nhập để truy cập trang quản trị.");
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // 3. Kiểm tra Authorization (Quyền)
        if (user.getRole() == ADMIN_ROLE) {
            // Là Admin (role = 1), cho phép truy cập
            // Forward tới Admin Dashboard JSP
            // LƯU Ý: Đây là một Forward không bảo mật. Nên chuyển sang /WEB-INF/admin/dashboard.jsp
            // Tuy nhiên, để giữ nguyên logic code, ta tạm thời để nó forward tới DashboardServlet (/dashboard)
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            
        } else {
            // Không phải Admin (role = 0), chuyển hướng về trang chủ
            req.setAttribute("roleError", "Bạn không có quyền truy cập trang này.");
            resp.sendRedirect(req.getContextPath());
        }
    }
}