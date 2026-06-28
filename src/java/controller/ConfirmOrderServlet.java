package controller;

import Entity.Cart;
import Entity.CartItem;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.ProductsModel; 
import java.io.IOException;

@WebServlet("/confirm-order")
public class ConfirmOrderServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        HttpSession session = req.getSession();
        String orderIdStr = req.getParameter("orderId");

        // Đặt thông báo thành công và xóa CART khỏi Session sau khi đặt hàng
        if (orderIdStr != null) {
            session.setAttribute("orderConfirmMsg", "Đặt hàng thành công! Mã đơn: #" + orderIdStr);
            session.removeAttribute("CART"); 
        }
        
        req.getRequestDispatcher("/confirm_order.jsp").forward(req, resp);
    }
    
    // --- PHƯƠNG THỨC XỬ LÝ XÁC NHẬN ĐẶT HÀNG ---
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession();
        Cart cart = (Cart) session.getAttribute("CART");
        
        if (cart == null || cart.isEmpty()) {
            session.setAttribute("MSG", "Lỗi: Giỏ hàng trống không thể đặt hàng.");
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }
        
        try (model.ProductsModel productsModel = new model.ProductsModel()) {
            
            // 2. [GIẢ ĐỊNH] LƯU ĐƠN HÀNG VÀO DB VÀ LẤY orderId MỚI TẠO
            // THAY THẾ DÒNG NÀY BẰNG LOGIC LƯU ĐƠN HÀNG THỰC TẾ CỦA BẠN
            // int newOrderId = orderModel.saveOrder(userInfo, cart); 
            int newOrderId = 12345; // Dùng ID giả định 
            
            // 3. TRỪ TỒN KHO VÀ LƯU CHI TIẾT ĐƠN HÀNG
            
            for (CartItem item : cart.getCartItems()) {
                // A. TRỪ TỒN KHO TRONG BẢNG `products`
                boolean stockReduced = productsModel.updateStockQuantity(item.getProductId(), -item.getQuantity());

                if (!stockReduced) {
                    // Lỗi: Tồn kho không đủ (nhờ kiểm tra ràng buộc trong DB)
                    session.setAttribute("MSG", "Rất tiếc, sản phẩm " + item.getProductName() + " đã hết hàng hoặc không tìm thấy ID sản phẩm.");
                    resp.sendRedirect(req.getContextPath() + "/checkout");
                    return;
                }
                
                // B. [GIẢ ĐỊNH] Lưu chi tiết đơn hàng (order details)
                // orderModel.saveOrderDetails(newOrderId, item);
            }
            
            // 4. CHUYỂN HƯỚNG THÀNH CÔNG
            resp.sendRedirect(req.getContextPath() + "/confirm-order?orderId=" + newOrderId);

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("MSG", "Lỗi hệ thống khi xử lý đơn hàng: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/checkout");
        }
    }
}