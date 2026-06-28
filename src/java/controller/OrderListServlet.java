package controller;

import Entity.Order;
import Entity.User;
import model.OrderModel;

import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

// Ánh xạ tới đường dẫn: /customer/orderHistory
@WebServlet(name = "OrderListServlet", urlPatterns = {"/customer/orderHistory"})
public class OrderListServlet extends HttpServlet {

    private final OrderModel orderModel = new OrderModel(); 

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("text/html;charset=UTF-8");
        HttpSession session = request.getSession();

        // 1. LẤY USER VÀ KIỂM TRA SESSION
        User loggedInUser = (User) session.getAttribute("loggedInUser");
        if (loggedInUser == null) {
            // Kiểm tra session user phổ biến khác
            loggedInUser = (User) session.getAttribute("currentUser");
        }
        
        if (loggedInUser == null) {
            // Chuyển hướng về login nếu không đăng nhập
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        int userId = loggedInUser.getUserId(); 

        try {
            // 2. GỌI MODEL ĐỂ LẤY DANH SÁCH ĐƠN HÀNG CỦA USER NÀY
            List<Order> allOrders = orderModel.getOrdersByUserId(userId); 
            
            // 3. PHÂN LOẠI ĐƠN HÀNG
            List<Order> pendingOrders = new ArrayList<>();
            List<Order> processedOrders = new ArrayList<>();
            
            for (Order order : allOrders) {
                // Giả định trạng thái chờ xử lý là "pending" hoặc "CHỜ XỬ LÝ"
                if ("pending".equalsIgnoreCase(order.getStatus()) || "CHỜ XỬ LÝ".equalsIgnoreCase(order.getStatus())) {
                    pendingOrders.add(order);
                } else {
                    processedOrders.add(order);
                }
            }
            
            // 4. CHUYỂN TIẾP ĐẾN JSP
            request.setAttribute("pendingOrders", pendingOrders);
            request.setAttribute("processedOrders", processedOrders); 
            
            // SỬA LỖI 404: Trỏ đến file JSP TỒN TẠI (order_history.jsp)
            request.getRequestDispatcher("/order_history.jsp").forward(request, response);

        } catch (SQLException | ClassNotFoundException e) {
            // Xử lý lỗi DB
            e.printStackTrace();
            request.setAttribute("errorMsg", "Lỗi truy vấn dữ liệu đơn hàng.");
            // Đảm bảo forward khi lỗi cũng trỏ đến trang lịch sử đơn hàng
            request.getRequestDispatcher("/order_history.jsp").forward(request, response); 
        }
    }
}