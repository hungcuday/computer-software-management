package controller;

import Entity.Order;
import Entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.OrderModel;

import java.io.IOException;

@WebServlet({"/cancel-order", "/customer/cancel-order"})
public class CancelOrderServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Chúng ta xử lý logic hủy trong doPost (an toàn hơn).
    // doGet sẽ gọi doPost để tiện test bằng trình duyệt (nếu muốn).
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // Redirect GET to POST handler so both URLs work for quick testing.
        doPost(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        // 1. Kiểm tra đăng nhập
        if (currentUser == null) {
            // Nếu bạn muốn giữ nguyên context path, dùng resp.sendRedirect(req.getContextPath() + "/login");
            resp.sendRedirect("login");
            return;
        }

        String orderIdStr = req.getParameter("orderId");
        if (orderIdStr == null || orderIdStr.isBlank()) {
            session.setAttribute("orderMsg", "Lỗi: Không tìm thấy mã đơn hàng!");
            resp.sendRedirect("order-history");
            return;
        }

        try {
            int orderId = Integer.parseInt(orderIdStr);
            int userId = currentUser.getUserId();

            OrderModel orderModel = new OrderModel();

            // 2. Lấy thông tin đơn hàng để kiểm tra trạng thái và chủ sở hữu
            Order order = orderModel.getOrderById(orderId);

            if (order == null || order.getUserId() != userId) {
                session.setAttribute("orderMsg", "Lỗi: Bạn không có quyền hủy đơn hàng này.");
                resp.sendRedirect("order-history");
                return;
            }

            // 3. Chỉ cho hủy khi đơn đang ở trạng thái Pending (chờ xử lý)
            if (!("PENDING".equalsIgnoreCase(order.getStatus()) || "CHỜ XỬ LÝ".equalsIgnoreCase(order.getStatus()))) {
                session.setAttribute("orderMsg", "Lỗi: Chỉ có thể hủy đơn hàng đang CHỜ XỬ LÝ.");
                resp.sendRedirect("order-detail-user?orderId=" + orderId);
                return;
            }

            // 4. Thực hiện hủy — ưu tiên method cancelOrderWithReason (nếu có),
            //    fallback sang cancelOrder (boolean) hoặc updateOrderStatus nếu không có.
            boolean canceled = false;
            try {
                // Try the String-returning method first (gives detailed reason)
                String res = orderModel.cancelOrderWithReason(orderId);
                if ("OK".equals(res)) {
                    canceled = true;
                } else {
                    // not OK -> set message with reason
                    if ("OrderNotFound".equals(res)) {
                        session.setAttribute("orderMsg", "Đơn không tồn tại.");
                    } else if ("AlreadyCancelled".equals(res)) {
                        session.setAttribute("orderMsg", "Đơn đã bị hủy trước đó.");
                    } else if (res != null && res.startsWith("ProductNotFound:")) {
                        String pid = res.substring("ProductNotFound:".length());
                        session.setAttribute("orderMsg", "Không tìm thấy sản phẩm (ID=" + pid + ") khi hoàn kho. Vui lòng liên hệ admin.");
                    } else {
                        session.setAttribute("orderMsg", "Lỗi khi hủy đơn: " + res);
                    }
                }
            } catch (NoSuchMethodError | AbstractMethodError e) {
                // If cancelOrderWithReason not present, try boolean cancelOrder()
                try {
                    canceled = orderModel.cancelOrder(orderId);
                } catch (NoSuchMethodError ex) {
                    // Fallback: chỉ update status (không an toàn, tồn kho không hoàn lại)
                    boolean ok = orderModel.updateOrderStatus(orderId, "CANCELLED");
                    if (ok) {
                        session.setAttribute("orderMsg", "Đơn đã hủy (chỉ đổi trạng thái). Lưu ý: tồn kho có thể chưa được hoàn trả.");
                        resp.sendRedirect("order-detail-user?orderId=" + orderId);
                        return;
                    } else {
                        session.setAttribute("orderMsg", "Lỗi: Không thể hủy đơn (update trạng thái thất bại).");
                        resp.sendRedirect("order-history");
                        return;
                    }
                }
            }

            if (canceled) {
                session.setAttribute("orderMsg", "Đơn hàng #" + orderId + " đã được hủy thành công. Tồn kho đã được hoàn trả.");
            } else {
                // nếu message chưa được set (ví dụ cancelOrder returned false), set generic msg
                if (session.getAttribute("orderMsg") == null) {
                    session.setAttribute("orderMsg", "Lỗi: Không thể hủy đơn hàng. Vui lòng thử lại.");
                }
            }

            resp.sendRedirect("order-detail-user?orderId=" + orderId);

        } catch (NumberFormatException e) {
            session.setAttribute("orderMsg", "Lỗi: Mã đơn hàng không hợp lệ.");
            resp.sendRedirect("order-history");
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("orderMsg", "Lỗi hệ thống khi hủy đơn hàng: " + e.getMessage());
            resp.sendRedirect("order-history");
        }
    }
}
    