package model;

import Entity.Order;
import Entity.OrderDetail;
import Entity.Cart;
import Entity.CartItem;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.sql.Types;

/**
 * OrderModel: chứa createOrder, các truy vấn lấy đơn, và cancelOrder để hoàn kho khi hủy.
 */
public class OrderModel {

    /**
     * TẠO ĐƠN HÀNG VÀ CHI TIẾT (Xử lý Transaction)
     */
    public int createOrder(Integer userId, Cart cart, String name, String tel, String address, String paymentMethod)
            throws SQLException, ClassNotFoundException {

        int orderId = 0;

        try (ketnoi kn = new ketnoi()) {
            Connection conn = kn.getConnection();
            conn.setAutoCommit(false); // Bắt đầu transaction

            try {
                // 1) Insert vào orders
                String sql = """
                             INSERT INTO orders (user_id, total, order_date, name, tel, address, payment_method, status)
                             VALUES (?, ?, NOW(), ?, ?, ?, ?, 'pending')
                             """;
                try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

                    ps.setObject(1, userId, Types.INTEGER);
                    ps.setDouble(2, cart.getTotalAmount());
                    ps.setString(3, name);
                    ps.setString(4, tel);
                    ps.setString(5, address);
                    ps.setString(6, paymentMethod);

                    int rowsAffected = ps.executeUpdate();

                    if (rowsAffected == 0) {
                         throw new SQLException("Lỗi: Không thể tạo đơn hàng, không có dòng nào được chèn.");
                    }

                    // Lấy orderId vừa được tạo
                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (rs.next()) {
                            orderId = rs.getInt(1);
                        } else {
                            throw new SQLException("Lỗi: Không lấy được Order ID sau khi insert.");
                        }
                    }
                }

                // 2) Insert chi tiết đơn hàng (orderdetails)
                String sql2 = """
                              INSERT INTO orderdetails (order_id, product_id, quantity, price, subtotal)
                              VALUES (?, ?, ?, ?, ?)
                              """;
                try (PreparedStatement ps2 = conn.prepareStatement(sql2)) {
                    for (CartItem it : cart.getItemList()) {
                        ps2.setInt(1, orderId);
                        ps2.setInt(2, it.getProductId());
                        ps2.setInt(3, it.getQuantity());
                        ps2.setDouble(4, it.getPrice());
                        ps2.setDouble(5, it.getLineTotal());
                        ps2.addBatch();
                    }
                    ps2.executeBatch();
                }

                conn.commit(); // Hoàn tất transaction

            } catch (Exception e) {
                conn.rollback(); // Nếu có lỗi, rollback
                e.printStackTrace();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }

        return orderId;
    }

    /**
     * Tries to cancel order and restore stock.
     * Returns "OK" on success, otherwise returns a reason code.
     */
    public String cancelOrderWithReason(int orderId) throws SQLException, ClassNotFoundException {
        try (ketnoi kn = new ketnoi()) {
            Connection conn = kn.getConnection();
            boolean prevAuto = conn.getAutoCommit();
            try {
                conn.setAutoCommit(false);

                // 1) Kiểm tra order tồn tại và lấy status
                String selOrder = "SELECT status FROM orders WHERE order_id = ?";
                String status = null;
                try (PreparedStatement ps = conn.prepareStatement(selOrder)) {
                    ps.setInt(1, orderId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            System.err.println("cancelOrderWithReason: Order not found: " + orderId);
                            return "OrderNotFound";
                        }
                        status = rs.getString("status");
                    }
                }

                if (status != null && (status.equalsIgnoreCase("CANCELLED") || status.equalsIgnoreCase("CANCELED"))) {
                    conn.rollback();
                    System.err.println("cancelOrderWithReason: Order already cancelled: " + orderId);
                    return "AlreadyCancelled";
                }

                // 2) Lấy chi tiết order
                String selItems = "SELECT product_id, quantity FROM orderdetails WHERE order_id = ?";
                List<Item> items = new ArrayList<>();
                try (PreparedStatement ps = conn.prepareStatement(selItems)) {
                    ps.setInt(1, orderId);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            items.add(new Item(rs.getInt("product_id"), rs.getInt("quantity")));
                        }
                    }
                }

                // Nếu không có item, vẫn cập nhật trạng thái là CANCELLED
                if (items.isEmpty()) {
                    String updOrderNoItems = "UPDATE orders SET status = ? WHERE order_id = ?";
                    try (PreparedStatement ps = conn.prepareStatement(updOrderNoItems)) {
                        ps.setString(1, "CANCELLED");
                        ps.setInt(2, orderId);
                        int r = ps.executeUpdate();
                        if (r == 0) {
                            conn.rollback();
                            System.err.println("cancelOrderWithReason: Failed to update order status (no items): " + orderId);
                            return "FailedToUpdateOrderStatus";
                        } else {
                            conn.commit();
                            return "OK";
                        }
                    }
                }

                // 3) Tăng tồn kho cho từng sản phẩm; kiểm tra rowsAffected
                String updStock = "UPDATE products SET stock_quantity = stock_quantity + ? WHERE product_id = ?";
                try (PreparedStatement psUpd = conn.prepareStatement(updStock)) {
                    for (Item it : items) {
                        psUpd.setInt(1, it.quantity);
                        psUpd.setInt(2, it.productId);
                        int rows = psUpd.executeUpdate();
                        if (rows == 0) {
                            // sản phẩm không tồn tại -> rollback
                            conn.rollback();
                            System.err.println("cancelOrderWithReason: Product not found for restore stock: product_id=" + it.productId + ", orderId=" + orderId);
                            return "ProductNotFound:" + it.productId;
                        }
                    }
                }

                // 4) Cập nhật trạng thái đơn hàng thành CANCELLED
                String updOrder = "UPDATE orders SET status = ? WHERE order_id = ?";
                try (PreparedStatement ps = conn.prepareStatement(updOrder)) {
                    ps.setString(1, "CANCELLED");
                    ps.setInt(2, orderId);
                    int rows = ps.executeUpdate();
                    if (rows == 0) {
                        conn.rollback();
                        System.err.println("cancelOrderWithReason: Failed to update order status after restoring stock: " + orderId);
                        return "FailedToUpdateOrderStatus";
                    }
                }

                conn.commit();
                System.out.println("cancelOrderWithReason: Successfully cancelled order " + orderId);
                return "OK";

            } catch (SQLException ex) {
                try { conn.rollback(); } catch (SQLException ignore) {}
                ex.printStackTrace();
                return "SQLException:" + ex.getMessage();
            } finally {
                try { conn.setAutoCommit(prevAuto); } catch (SQLException ignored) {}
            }
        }
    }

    /** Wrapper boolean for compatibility */
    public boolean cancelOrder(int orderId) throws SQLException, ClassNotFoundException {
        String res = cancelOrderWithReason(orderId);
        return "OK".equals(res);
    }

    // Helper nội bộ
    private static class Item {
        int productId;
        int quantity;
        Item(int p, int q) { productId = p; quantity = q; }
    }

    // --- Các phương thức ADMIN (Giữ nguyên) ---

    // 1. Lấy danh sách tất cả đơn hàng
    public List<Order> getAllOrders() throws SQLException, ClassNotFoundException {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT * FROM orders ORDER BY order_id DESC";

        try (ketnoi kn = new ketnoi();
             Connection conn = kn.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Order order = new Order();
                order.setOrderId(rs.getInt("order_id"));
                order.setUserId(rs.getInt("user_id"));
                order.setTotal(rs.getDouble("total"));
                order.setOrderDate(rs.getTimestamp("order_date"));
                order.setName(rs.getString("name"));
                order.setTel(rs.getString("tel"));
                order.setAddress(rs.getString("address"));
                order.setPaymentMethod(rs.getString("payment_method"));
                order.setStatus(rs.getString("status"));
                orders.add(order);
            }
        }
        return orders;
    }

    // 2. Lấy thông tin chính của 1 đơn hàng
    public Order getOrderById(int orderId) throws SQLException, ClassNotFoundException {
        Order order = null;
        String sql = "SELECT * FROM orders WHERE order_id = ?";

        try (ketnoi kn = new ketnoi();
             Connection conn = kn.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    order = new Order();
                    order.setOrderId(rs.getInt("order_id"));
                    order.setUserId(rs.getInt("user_id"));
                    order.setTotal(rs.getDouble("total"));
                    order.setOrderDate(rs.getTimestamp("order_date"));
                    order.setName(rs.getString("name"));
                    order.setTel(rs.getString("tel"));
                    order.setAddress(rs.getString("address"));
                    order.setPaymentMethod(rs.getString("payment_method"));
                    order.setStatus(rs.getString("status"));
                }
            }
        }
        return order;
    }

    // 3. Lấy chi tiết các sản phẩm trong đơn hàng
    public List<OrderDetail> getOrderDetailsByOrderId(int orderId) throws SQLException, ClassNotFoundException {
        List<OrderDetail> details = new ArrayList<>();
        // JOIN với bảng products để lấy tên và ảnh sản phẩm
        String sql = "SELECT od.*, p.product_name, p.image " +
                     "FROM orderdetails od INNER JOIN products p ON od.product_id = p.product_id " +
                     "WHERE od.order_id = ?";

        try (ketnoi kn = new ketnoi();
             Connection conn = kn.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderDetail d = new OrderDetail();
                    d.setDetailId(rs.getInt("detail_id"));
                    d.setOrderId(rs.getInt("order_id"));
                    d.setProductId(rs.getInt("product_id"));
                    d.setProductName(rs.getString("product_name"));
                    d.setImage(rs.getString("image"));
                    d.setQuantity(rs.getInt("quantity"));
                    d.setPrice(rs.getDouble("price"));
                    d.setSubtotal(rs.getDouble("subtotal"));
                    details.add(d);
                }
            }
        }
        return details;
    }

    // 4. Cập nhật trạng thái đơn hàng
    public boolean updateOrderStatus(int orderId, String newStatus) throws SQLException, ClassNotFoundException {
        String sql = "UPDATE orders SET status=? WHERE order_id=?";

        try (ketnoi kn = new ketnoi();
             Connection conn = kn.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, newStatus);
            ps.setInt(2, orderId);
            return ps.executeUpdate() > 0;
        }
    }

    public List<Order> getOrdersByUserId(int userId) throws SQLException, ClassNotFoundException {
        List<Order> orders = new ArrayList<>();
        // Sắp xếp theo order_date MỚI NHẤT (DESC) để hiển thị đơn hàng gần đây trước
        String sql = "SELECT * FROM orders WHERE user_id = ? ORDER BY order_date DESC";

        try (ketnoi kn = new ketnoi();
             Connection conn = kn.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order order = new Order();
                    // Khớp với các thuộc tính trong Entity.Order của bạn
                    order.setOrderId(rs.getInt("order_id"));
                    order.setUserId(rs.getInt("user_id"));
                    order.setTotal(rs.getDouble("total")); // total là tên cột tương ứng với totalAmount/total
                    order.setOrderDate(rs.getTimestamp("order_date"));
                    order.setName(rs.getString("name"));
                    order.setTel(rs.getString("tel"));
                    order.setAddress(rs.getString("address"));
                    order.setPaymentMethod(rs.getString("payment_method"));
                    order.setStatus(rs.getString("status"));

                    orders.add(order);
                }
            }
        }
        return orders;
    }
    
    
    public int getTotalOrderCount() throws SQLException, ClassNotFoundException {
    String sql = "SELECT COUNT(order_id) FROM orders";
    int count = 0;
    
    // Sử dụng try-with-resources để đảm bảo kết nối được đóng an toàn
    try (ketnoi kn = new ketnoi();
         Connection conn = kn.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql);
         ResultSet rs = ps.executeQuery()) {
        
        if (rs.next()) {
            count = rs.getInt(1); // Lấy giá trị cột COUNT
        }
        
    } catch (SQLException e) {
        e.printStackTrace();
        throw e;
    }
    return count;
}
    
    
    // Trong OrderModel.java

/**
 * Lấy danh sách đơn hàng theo trang (Sử dụng LIMIT và OFFSET)
 */
public List<Order> getOrdersByPage(int pageIndex, int pageSize) throws SQLException, ClassNotFoundException {
    List<Order> orders = new ArrayList<>();
    
    // Tính toán OFFSET: Vị trí bắt đầu = (Chỉ mục trang - 1) * Kích thước trang
    int offset = (pageIndex - 1) * pageSize;
    
    // SQL: Sắp xếp theo ID giảm dần (đơn hàng mới nhất lên đầu)
    String sql = "SELECT * FROM orders ORDER BY order_id DESC LIMIT ? OFFSET ?"; 
    
    // Đảm bảo sử dụng try-with-resources để tự đóng kết nối
    try (ketnoi kn = new ketnoi();
         Connection conn = kn.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql)) {
        
        ps.setInt(1, pageSize); // Tham số 1: LIMIT (Số lượng đơn hàng tối đa: 10)
        ps.setInt(2, offset);   // Tham số 2: OFFSET (Vị trí bắt đầu)
        
        try (ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                // Ánh xạ dữ liệu từ ResultSet sang Order Entity (Lặp lại logic mapping)
                Order order = new Order();
                order.setOrderId(rs.getInt("order_id"));
                order.setUserId(rs.getInt("user_id"));
                order.setTotal(rs.getDouble("total"));
                order.setOrderDate(rs.getTimestamp("order_date"));
                order.setName(rs.getString("name"));
                order.setTel(rs.getString("tel"));
                order.setAddress(rs.getString("address"));
                order.setPaymentMethod(rs.getString("payment_method"));
                order.setStatus(rs.getString("status"));
                orders.add(order);
            }
        }
        
    } catch (SQLException e) {
        e.printStackTrace();
        throw e;
    }
    return orders;
}

}
