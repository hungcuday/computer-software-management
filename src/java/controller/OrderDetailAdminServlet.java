package controller;

import Entity.Order;
import Entity.OrderDetail;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.OrderModel;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/order-detail") // URL để xem chi tiết
public class OrderDetailAdminServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        OrderModel orderModel = new OrderModel();
        
        try {
            // 1. Lấy orderId từ request
            int orderId = Integer.parseInt(req.getParameter("orderId"));
            
            // 2. Gọi Model để lấy dữ liệu
            Order order = orderModel.getOrderById(orderId); 
            List<OrderDetail> details = orderModel.getOrderDetailsByOrderId(orderId);

            if (order == null) {
                // Xử lý trường hợp không tìm thấy đơn hàng
                resp.sendRedirect("orders?error=order_not_found");
                return;
            }

            // 3. Set Attribute và Forward tới View
            req.setAttribute("order", order); 
            req.setAttribute("details", details); 
            
            // DÒNG NÀY ĐÃ ĐƯỢC SỬA: Bỏ "/WEB-INF/admin/" để trỏ thẳng tới file ở thư mục gốc webapp
            req.getRequestDispatcher("/order_detail_admin.jsp").forward(req, resp);
            
        } catch (NumberFormatException e) {
            // Lỗi khi orderId không phải là số
            resp.sendRedirect("orders?error=invalid_id");
        } catch (Exception e) {
            e.printStackTrace(); 
            // Nếu lỗi CSDL, cố gắng chuyển hướng về trang danh sách
            resp.sendRedirect("orders?error=db_error"); 
        }
    }
}