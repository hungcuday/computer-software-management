package controller;

import Entity.Order;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.OrderModel;
import java.io.IOException;
import java.util.List;

@WebServlet(urlPatterns = {"/admin/OrderListAdmin", "/admin/orders"})
public class OrderListAdminServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private OrderModel orderModel;

    @Override
    public void init() throws ServletException {
        try {
            orderModel = new OrderModel();
        } catch (Exception e) {
            throw new ServletException("Khởi tạo OrderModel thất bại", e);
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        final int PAGE_SIZE = 10;
        int pageIndex = 1;
        try {
            String pageParam = req.getParameter("page");
            if (pageParam != null) {
                pageIndex = Integer.parseInt(pageParam);
            }
        } catch (NumberFormatException e) {
            pageIndex = 1;
        }

        try {
            int totalOrders = orderModel.getTotalOrderCount();
            int totalPages = (int) Math.ceil((double) totalOrders / PAGE_SIZE);

            if (pageIndex < 1) pageIndex = 1;
            if (pageIndex > totalPages && totalPages > 0) pageIndex = totalPages;

            List<Order> orderList = orderModel.getOrdersByPage(pageIndex, PAGE_SIZE);

            req.setAttribute("orderList", orderList);
            req.setAttribute("currentPage", pageIndex);
            req.setAttribute("totalPages", totalPages);

            // Chú ý đường dẫn JSP: thay đổi nếu bạn để trong WEB-INF hoặc thư mục khác
            req.getRequestDispatcher("/order_list_admin.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMessage", "Lỗi CSDL khi tải danh sách đơn hàng: " + e.getMessage());
            req.getRequestDispatcher("/error.jsp").forward(req, resp);
        }
    }
}
