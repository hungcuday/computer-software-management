package controller;

import Entity.Order;
import Entity.OrderDetail;
import Entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.OrderModel; 

import java.io.IOException;
import java.util.List;

/**
 * Servlet xử lý yêu cầu xem chi tiết đơn hàng của người dùng.
 * Đã sửa ánh xạ để chấp nhận đường dẫn có tiền tố /customer/
 */
@WebServlet(urlPatterns = {"/order-detail-user", "/customer/order-detail-user"}) // <-- ĐÃ SỬA DÒNG NÀY
public class UserOrderDetailServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User currentUser = (User) session.getAttribute("currentUser");
        
        // Bổ sung kiểm tra session khác, nếu cần (như đã thảo luận trước đó)
        if (currentUser == null) {
            currentUser = (User) session.getAttribute("loggedInUser");
        }
        
        // --- 1. Kiểm tra đăng nhập ---
        if (currentUser == null) {
            // Chuyển hướng người dùng về trang đăng nhập nếu chưa đăng nhập
            // Nên dùng Context Path để đảm bảo hoạt động đúng
            resp.sendRedirect(req.getContextPath() + "/login"); 
            return;
        }

        String orderIdStr = req.getParameter("orderId");
        
        // Kiểm tra xem tham số orderId có bị thiếu không
        if (orderIdStr == null || orderIdStr.isBlank()) {
            // Đảm bảo chuyển hướng về đường dẫn chính xác của lịch sử đơn hàng
            resp.sendRedirect(req.getContextPath() + "/customer/orderHistory?error=missing_id"); 
            return;
        }

        try {
            int orderId = Integer.parseInt(orderIdStr);
            int userId = currentUser.getUserId();
            
            OrderModel orderModel = new OrderModel();

            // --- 2. Lấy thông tin chính của đơn hàng ---
            Order order = orderModel.getOrderById(orderId);
            
            // --- 3. Bảo mật: Đảm bảo đơn hàng này thuộc về người dùng hiện tại ---
            if (order == null || order.getUserId() != userId) {
                // Nếu đơn hàng không tồn tại hoặc không phải của người dùng này
                resp.sendRedirect(req.getContextPath() + "/customer/orderHistory?error=unauthorized");
                return;
            }

            // --- 4. Lấy chi tiết các sản phẩm trong đơn hàng ---
            List<OrderDetail> details = orderModel.getOrderDetailsByOrderId(orderId);

            // --- 5. Đặt Attributes và Forward đến JSP ---
            req.setAttribute("order", order);
            req.setAttribute("details", details);
            req.getRequestDispatcher("/order_detail_user.jsp").forward(req, resp);

        } catch (NumberFormatException e) {
            // Xử lý nếu orderId không phải là số
            resp.sendRedirect(req.getContextPath() + "/customer/orderHistory?error=invalid_id");
        } catch (Exception e) {
            // Xử lý lỗi hệ thống
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/customer/orderHistory?error=db_error");
        }
    }
}