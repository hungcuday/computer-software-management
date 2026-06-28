package controller;

import Entity.Cart;
import Entity.CartItem;
import Entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.OrderModel;
import model.ProductsModel;

import java.io.IOException;

/**
 * CheckoutServlet: kiểm tra tồn kho trước khi tạo đơn, sau đó trừ tồn kho.
 */
@WebServlet("/checkout")
public class CheckoutServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private String ctx(HttpServletRequest req) {
        return req.getContextPath();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        Cart cart = (Cart) session.getAttribute("CART");

        if (cart == null || cart.isEmpty()) {
            session.setAttribute("checkoutMsg", "Giỏ hàng trống. Vui lòng thêm sản phẩm.");
            resp.sendRedirect(ctx(req) + "/cart");
            return;
        }

        if (session.getAttribute("currentUser") == null) {
            session.setAttribute("loginMsg", "Vui lòng đăng nhập để tiến hành thanh toán.");
            resp.sendRedirect(ctx(req) + "/login");
            return;
        }

        req.getRequestDispatcher("/checkout.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession();

        Cart cart = (Cart) session.getAttribute("CART");
        User currentUser = (User) session.getAttribute("currentUser");

        // 1) Kiểm tra giỏ/đăng nhập
        if (cart == null || cart.isEmpty()) {
            session.setAttribute("checkoutMsg", "Giỏ hàng trống, không thể đặt hàng!");
            resp.sendRedirect(ctx(req) + "/cart");
            return;
        }
        Integer userId = (currentUser != null) ? currentUser.getUserId() : null;
        if (userId == null) {
            session.setAttribute("loginMsg", "Vui lòng đăng nhập trước khi đặt hàng.");
            resp.sendRedirect(ctx(req) + "/login");
            return;
        }

        // 2) Lấy dữ liệu form
        String name = req.getParameter("name");
        String tel = req.getParameter("tel");
        String address = req.getParameter("address");
        String paymentMethod = req.getParameter("paymentMethod");

        // Nếu user submit form rỗng (chỉ bấm nút) -> redirect về GET
        boolean formMissingCompletely =
                name == null && tel == null && address == null && paymentMethod == null;
        if (formMissingCompletely) {
            resp.sendRedirect(ctx(req) + "/checkout");
            return;
        }

        // Chuẩn hóa và validate nhanh
        name = (name != null) ? name.trim() : "";
        tel = (tel != null) ? tel.trim() : "";
        address = (address != null) ? address.trim() : "";
        paymentMethod = (paymentMethod != null) ? paymentMethod.trim() : "";

        if (name.isEmpty() || tel.isEmpty() || address.isEmpty() || paymentMethod.isEmpty()) {
            session.setAttribute("checkoutMsg", "Vui lòng nhập đầy đủ thông tin và chọn phương thức thanh toán.");
            resp.sendRedirect(ctx(req) + "/checkout");
            return;
        }

        // 3) Kiểm tra tồn kho trước khi tạo đơn (để tránh tạo order rồi mới phát hiện thiếu hàng)
        try (ProductsModel pmCheck = new ProductsModel()) {
            for (CartItem item : cart.getItemList()) {
                int pid = item.getProductId();
                int wantQty = item.getQuantity();

                // findById() phải trả Product có getStockQuantity()
                var prod = pmCheck.findById(pid);
                if (prod == null) {
                    session.setAttribute("checkoutMsg", "Sản phẩm (ID=" + pid + ") không tồn tại.");
                    resp.sendRedirect(ctx(req) + "/cart");
                    return;
                }
                int stock = prod.getStockQuantity();
                if (stock < wantQty) {
                    session.setAttribute("checkoutMsg",
                            "Sản phẩm \"" + prod.getProductName() + "\" chỉ còn " + stock
                                    + " nhưng bạn đặt " + wantQty + ". Vui lòng điều chỉnh giỏ hàng.");
                    resp.sendRedirect(ctx(req) + "/cart");
                    return;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("checkoutMsg", "Lỗi khi kiểm tra tồn kho: " + e.getMessage());
            resp.sendRedirect(ctx(req) + "/checkout");
            return;
        }

        // 4) Tạo đơn hàng (OrderModel.createOrder) - giữ nguyên cách gọi bạn đã dùng
        try {
            OrderModel om = new OrderModel();
            int orderId = om.createOrder(userId, cart, name, tel, address, paymentMethod);

            if (orderId > 0) {
                // 5) Sau khi tạo đơn thành công -> trừ tồn kho
                boolean allOk = true;
                try (ProductsModel pm = new ProductsModel()) {
                    for (CartItem item : cart.getItemList()) {
                        boolean ok = pm.updateStockQuantity(item.getProductId(), -item.getQuantity());
                        if (!ok) {
                            // Log lỗi, đánh dấu ko ok (cần xử lý thêm tuỳ nghiệp vụ)
                            System.err.println("LỖI: Không thể trừ tồn kho cho productId=" + item.getProductId());
                            allOk = false;
                        }
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                    allOk = false;
                }

                if (!allOk) {
                    // KHuyến nghị: bạn nên rollback order trong DB ở đây nếu cần. Ở ví dụ này chỉ báo lỗi.
                    session.setAttribute("checkoutMsg", "Đơn hàng đã được tạo nhưng xảy ra lỗi khi cập nhật tồn kho. Vui lòng liên hệ admin.");
                    resp.sendRedirect(ctx(req) + "/order-error?orderId=" + orderId);
                    return;
                }

                // 6) Thành công: xóa giỏ hàng và chuyển tới trang xác nhận
                cart.clear();
                session.removeAttribute("CART");
                resp.sendRedirect(ctx(req) + "/confirm-order?orderId=" + orderId);
                return;

            } else {
                session.setAttribute("checkoutMsg", "Không thể tạo đơn hàng. Vui lòng thử lại.");
                resp.sendRedirect(ctx(req) + "/checkout");
                return;
            }

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("checkoutMsg", "Lỗi khi đặt hàng: " + e.getMessage());
            resp.sendRedirect(ctx(req) + "/checkout");
        }
    }
}
