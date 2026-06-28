package controller;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.OrderModel;
import java.io.IOException;

@WebServlet("/admin/update-order-status") // URL để xử lý cập nhật trạng thái
public class UpdateOrderStatusServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Đảm bảo encoding cho tiếng Việt
        req.setCharacterEncoding("UTF-8");
        
        OrderModel orderModel = new OrderModel();
        
        try {
            // 1. Lấy tham số
            int orderId = Integer.parseInt(req.getParameter("orderId"));
            String status = req.getParameter("status"); 

            // 2. Gọi Model để cập nhật
            boolean success = orderModel.updateOrderStatus(orderId, status);
            
            // 3. Chuyển hướng về trang chi tiết đơn hàng
            if (success) {
                resp.sendRedirect("order-detail?orderId=" + orderId + "&msg=update_success");
            } else {
                 resp.sendRedirect("order-detail?orderId=" + orderId + "&error=update_failed");
            }

        } catch (NumberFormatException e) {
            // Nếu có lỗi, cố gắng chuyển hướng về trang danh sách
            resp.sendRedirect("orders?error=invalid_id");
        } catch (Exception e) {
            e.printStackTrace();
            // Nếu có lỗi, cố gắng chuyển hướng về trang chi tiết (nếu có orderId)
            // hoặc trang danh sách (nếu không bắt được orderId)
            String orderIdParam = req.getParameter("orderId");
            if (orderIdParam != null && !orderIdParam.isEmpty()) {
                 resp.sendRedirect("order-detail?orderId=" + orderIdParam + "&error=db_error");
            } else {
                resp.sendRedirect("orders?error=db_error");
            }
        }
    }
}