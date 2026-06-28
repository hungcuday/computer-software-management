package Entity;

public class OrderDetail {
    private int detailId;
    private int orderId;
    private int productId;
    private String productName; // <-- ĐÃ THÊM
    private String image;       // <-- ĐÃ THÊM
    private int quantity;
    private double price;
    private double subtotal;

    // --- Getters ---
    public int getDetailId() { return detailId; }
    public int getOrderId() { return orderId; }
    public int getProductId() { return productId; }
    public String getProductName() { return productName; } // <-- GETTER MỚI
    public String getImage() { return image; }             // <-- GETTER MỚI
    public int getQuantity() { return quantity; }
    public double getPrice() { return price; }
    public double getSubtotal() { return subtotal; }

    // --- Setters ---
    public void setDetailId(int detailId) { this.detailId = detailId; }
    public void setOrderId(int orderId) { this.orderId = orderId; }
    public void setProductId(int productId) { this.productId = productId; }
    public void setProductName(String productName) { this.productName = productName; } // <-- SETTER MỚI
    public void setImage(String image) { this.image = image; }                         // <-- SETTER MỚI
    public void setQuantity(int quantity) { this.quantity = quantity; }
    public void setPrice(double price) { this.price = price; }
    public void setSubtotal(double subtotal) { this.subtotal = subtotal; }
}