package model;

import Entity.Review;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Xử lý tất cả nghiệp vụ liên quan đến bảng reviews.
 * Bảng reviews:
 *  - review_id
 *  - user_id
 *  - product_id
 *  - order_id
 *  - rating
 *  - comment
 *  - review_date
 *
 * Yêu cầu:
 *  - User chỉ được đánh giá khi đã mua sản phẩm (đơn hàng status = 'delivered' hoặc 'completed')
 *  - Mỗi user chỉ đánh giá 1 lần cho 1 sản phẩm trong 1 đơn hàng (1 order_id + product_id + user_id).
 */
public class ReviewModel {

    /**
     * Lưu 1 đánh giá mới vào CSDL.
     */
    public boolean saveReview(int userId, int productId, int orderId, int rating, String comment)
            throws SQLException, ClassNotFoundException {

        // nếu cột review_date có DEFAULT CURRENT_TIMESTAMP thì có thể bỏ NOW()
        String sql = "INSERT INTO reviews (user_id, product_id, order_id, rating, comment, review_date) "
                   + "VALUES (?, ?, ?, ?, ?, NOW())";

        try (ketnoi kn = new ketnoi();
             Connection conn = kn.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setInt(2, productId);
            ps.setInt(3, orderId);
            ps.setInt(4, rating);
            ps.setString(5, comment);

            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Kiểm tra user đã đánh giá sản phẩm này trong đơn hàng này chưa.
     * Dùng khi bạn muốn chặn 1 user đánh giá 2 lần cho cùng 1 order + product.
     */
    public boolean hasUserReviewedProductInOrder(int userId, int productId, int orderId)
            throws SQLException, ClassNotFoundException {

        String sql = "SELECT COUNT(*) FROM reviews "
                   + "WHERE user_id = ? AND product_id = ? AND order_id = ?";

        try (ketnoi kn = new ketnoi();
             Connection conn = kn.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setInt(2, productId);
            ps.setInt(3, orderId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }

    // ------------------------------------------------------------------
    //  KIỂM TRA QUYỀN ĐÁNH GIÁ (dùng khi hiển thị nút / form đánh giá)
    // ------------------------------------------------------------------

    /**
     * Kiểm tra xem người dùng có đủ điều kiện để đánh giá sản phẩm hay không:
     *
     *  - User phải có ít nhất 1 order chứa product_id đó.
     *  - Đơn hàng phải có status = 'delivered' hoặc 'completed'.
     *  - Với mỗi (user, product, order) chỉ được đánh giá 1 lần.
     *
     *  Nếu COUNT > 0 nghĩa là user còn ít nhất 1 đơn đủ điều kiện và chưa đánh giá.
     */
    public boolean isReviewEligible(int userId, int productId) 
        throws SQLException, ClassNotFoundException {

    String sql = """
        SELECT COUNT(od.order_id)
        FROM orderdetails od
        JOIN orders o ON od.order_id = o.order_id
        LEFT JOIN reviews r
            ON r.order_id = o.order_id
           AND r.product_id = od.product_id
           AND r.user_id = o.user_id
        WHERE o.user_id = ?
          AND od.product_id = ?
          AND LOWER(o.status) IN ('delivered', 'đã giao thành công', 'completed')
          AND r.review_id IS NULL
        """;

    try (ketnoi kn = new ketnoi();
         Connection conn = kn.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql)) {

        ps.setInt(1, userId);
        ps.setInt(2, productId);

        try (ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        }
    }
    return false;
}


    // ------------------------------------------------------------------
    //  LẤY DANH SÁCH REVIEW CHO TRANG CHI TIẾT SẢN PHẨM
    // ------------------------------------------------------------------

    /**
     * Lấy toàn bộ đánh giá của 1 sản phẩm.
     * JOIN với users để lấy username người đánh giá.
     */
    public List<Review> getReviewsByProductId(int productId)
            throws SQLException, ClassNotFoundException {

        List<Review> reviews = new ArrayList<>();

        String sql = """
            SELECT r.*, u.username
            FROM reviews r
            JOIN users u ON r.user_id = u.user_id
            WHERE r.product_id = ?
            ORDER BY r.review_date DESC
            """;

        try (ketnoi kn = new ketnoi();
             Connection conn = kn.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, productId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Review review = new Review();
                    review.setReviewId(rs.getInt("review_id"));
                    review.setUserId(rs.getInt("user_id"));
                    review.setProductId(rs.getInt("product_id"));
                    review.setOrderId(rs.getInt("order_id"));
                    review.setRating(rs.getInt("rating"));
                    review.setComment(rs.getString("comment"));
                    review.setReviewDate(rs.getTimestamp("review_date"));
                    review.setUserName(rs.getString("username")); // field thêm trong Entity.Review
                    reviews.add(review);
                }
            }
        }

        return reviews;
    }

    // ------------------------------------------------------------------
    //  (OPTIONAL) LẤY ĐIỂM TRUNG BÌNH CHO SẢN PHẨM
    // ------------------------------------------------------------------

    /**
     * Lấy điểm đánh giá trung bình của 1 sản phẩm.
     * Có thể dùng để hiển thị 4.5 / 5 sao trên product_detail.jsp.
     */
    public double getAverageRatingByProductId(int productId)
            throws SQLException, ClassNotFoundException {

        String sql = "SELECT AVG(rating) FROM reviews WHERE product_id = ?";

        try (ketnoi kn = new ketnoi();
             Connection conn = kn.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, productId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble(1);
                }
            }
        }
        return 0.0;
    }
}
