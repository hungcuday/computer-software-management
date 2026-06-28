package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;
import model.SanPhamModel;
import model.ReviewModel; // Import ReviewModel
import Entity.Product;
import Entity.Review;     // Import Review Entity

@WebServlet("/product-detail")
public class ProductDetailServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String idStr = req.getParameter("id");
        if (idStr == null || idStr.isBlank()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Thiếu tham số id");
            return;
        }

        try (SanPhamModel sanPhamModel = new SanPhamModel()) {
            int id = Integer.parseInt(idStr);
            
            // Khởi tạo ReviewModel
            ReviewModel reviewModel = new ReviewModel();

            // 1) Lấy sản phẩm chính
            Product p = sanPhamModel.findById(id);
            if (p == null) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy sản phẩm");
                return;
            }

            // 2) Lấy sản phẩm liên quan
            List<Product> related = sanPhamModel.related(
                p.getProductId(),
                p.getCategory(),
                p.getBrand(),
                8
            );
            
            // 3) Lấy Đánh giá và Tính Điểm Trung bình (NEW LOGIC)
            List<Review> reviews = reviewModel.getReviewsByProductId(id);
            double averageRating = calculateAverageRating(reviews);


            // 4) Đặt Attributes và Forward
            req.setAttribute("p", p);
            req.setAttribute("related", related);
            req.setAttribute("reviews", reviews);             // <-- Gửi danh sách đánh giá
            req.setAttribute("averageRating", averageRating); // <-- Gửi điểm trung bình

            req.getRequestDispatcher("/product_detail.jsp").forward(req, resp);

        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Tham số id không hợp lệ");
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
    
    /**
     * Phương thức tính điểm trung bình từ danh sách đánh giá.
     */
    private double calculateAverageRating(List<Review> reviews) {
        if (reviews == null || reviews.isEmpty()) {
            return 0.0;
        }
        int totalRating = 0;
        for (Review review : reviews) {
            totalRating += review.getRating();
        }
        // Làm tròn đến 1 chữ số thập phân
        return Math.round((double) totalRating / reviews.size() * 10.0) / 10.0;
    }
}