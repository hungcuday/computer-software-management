package controller;

import Entity.User;
import model.ReviewModel;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/ReviewServlet")
public class ReviewServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Lấy user từ session
        HttpSession session = request.getSession(false);
        User user = null;
        if (session != null) {
            // Ưu tiên lấy currentUser cho đúng với LoginServlet
            user = (User) session.getAttribute("currentUser");
            if (user == null) {
                // phòng trường hợp sau này bạn dùng "user"
                user = (User) session.getAttribute("user");
            }
        }

        // Nếu chưa đăng nhập -> về trang /login (servlet), không phải login.jsp
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        int userId    = user.getUserId();
        int productId = Integer.parseInt(request.getParameter("product_id"));
        int orderId   = Integer.parseInt(request.getParameter("order_id"));
        int rating    = Integer.parseInt(request.getParameter("rating"));
        String comment = request.getParameter("comment");

        ReviewModel rm = new ReviewModel();

        try {
            // Đã đánh giá sản phẩm này trong đơn này chưa?
            if (rm.hasUserReviewedProductInOrder(userId, productId, orderId)) {
                response.sendRedirect(request.getContextPath()
                        + "/product-detail?id=" + productId + "&err=reviewed");
                return;
            }

            // Có đủ điều kiện đánh giá product này không?
            if (!rm.isReviewEligible(userId, productId)) {
                response.sendRedirect(request.getContextPath()
                        + "/product-detail?id=" + productId + "&err=not_allowed");
                return;
            }

            // Lưu đánh giá
            boolean ok = rm.saveReview(userId, productId, orderId, rating, comment);

            // Xong thì quay về trang chi tiết sản phẩm, KHÔNG logout, KHÔNG về login
            if (ok) {
                response.sendRedirect(request.getContextPath()
                        + "/product-detail?id=" + productId + "&success=1");
            } else {
                response.sendRedirect(request.getContextPath()
                        + "/product-detail?id=" + productId + "&err=save_failed");
            }

        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath()
                    + "/product-detail?id=" + productId + "&err=exception");
        }
    }
}
