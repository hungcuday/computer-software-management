package controller;

import Entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import model.UserModel;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    private static final int ADMIN_ROLE = 1;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        // ✅ Kiểm tra đăng nhập và quyền admin
        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        } else if (currentUser.getRole() != ADMIN_ROLE) {
            // Nếu không phải admin → chặn vào admin panel
            req.getSession().setAttribute("error", "Bạn không có quyền truy cập trang quản trị!");
            resp.sendRedirect(req.getContextPath() + "/products"); // quay về trang user thường
            return;
        }

        // ✅ Nếu là admin, load dữ liệu
        try {
            // Giả định bạn có UserModel, nếu chưa thì cứ giữ giá trị mẫu
            req.setAttribute("totalProducts", 125);
            req.setAttribute("pendingOrders", 8);
            req.setAttribute("newUsers", 5);
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("dataError", "Lỗi khi tải dữ liệu Dashboard.");
        }

        // ✅ Forward đúng đường dẫn (JSP nằm trong WEB-INF)
     req.getRequestDispatcher("/dashboard.jsp").forward(req, resp);


    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }
}
