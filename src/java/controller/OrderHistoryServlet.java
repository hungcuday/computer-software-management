package controller;

import Entity.Order;
import Entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.OrderModel; // Đảm bảo lớp này tồn tại

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

/**
 * Servlet xử lý yêu cầu xem Lịch sử Đơn hàng của người dùng.
 * Ánh xạ tới đường dẫn: /order-history
 */
@WebServlet("/order-history")
public class OrderHistoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        HttpSession session = req.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        // --- 1. Kiểm tra đăng nhập ---
        if (currentUser == null) {
            session.setAttribute("loginMsg", "Vui lòng đăng nhập để xem lịch sử đơn hàng.");
            resp.sendRedirect("login"); 
            return;
        }

        try {
            int userId = currentUser.getUserId();
            OrderModel orderModel = new OrderModel();
            
            // --- 2. Lấy TẤT CẢ đơn hàng của người dùng ---
            List<Order> allOrders = orderModel.getOrdersByUserId(userId);
            
            // --- 3. Phân loại đơn hàng (Tách đơn hàng Chờ xử lý và Đã hoàn tất/Hủy) ---
            
            // Đơn hàng chờ xử lý (PENDING)
            List<Order> pendingOrders = allOrders.stream()
                .filter(order -> "PENDING".equalsIgnoreCase(order.getStatus()) || 
                                 "CHỜ XỬ LÝ".equalsIgnoreCase(order.getStatus()))
                .collect(Collectors.toList());
            
            // Đơn hàng đã xử lý, đã giao hoặc đã hủy
            List<Order> processedOrders = allOrders.stream()
                .filter(order -> !("PENDING".equalsIgnoreCase(order.getStatus()) || 
                                   "CHỜ XỬ LÝ".equalsIgnoreCase(order.getStatus())))
                .collect(Collectors.toList());
            
            // --- 4. Đặt attributes và chuyển hướng đến JSP ---
            req.setAttribute("pendingOrders", pendingOrders);
            req.setAttribute("processedOrders", processedOrders);
            
            // File JSP để hiển thị danh sách
            req.getRequestDispatcher("/order_history.jsp").forward(req, resp);
            
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "Không thể tải lịch sử đơn hàng do lỗi hệ thống.");
            req.getRequestDispatcher("/order_history.jsp").forward(req, resp);
        }
    }
}