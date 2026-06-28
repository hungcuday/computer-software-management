package Entity;

public class CartItem {
    private int productId;
    private String productName;
    private double price;     // đơn giá
    private int quantity;
    private String image;     // tùy bạn có dùng hay không

    public CartItem(int productId, String productName, double price, int quantity) {
        this(productId, productName, price, quantity, null);
    }

    public CartItem(int productId, String productName, double price, int quantity, String image) {
        this.productId   = productId;
        this.productName = productName;
        this.price       = price;
        this.quantity    = quantity;
        this.image       = image;
    }

    // === GETTERs ===
    public int getProductId() { return productId; }
    public String getProductName() { return productName; }
    public double getPrice() { return price; }            // ✅ alias getPrice()
    public int getQuantity() { return quantity; }
    public String getImage() { return image; }

    // === SETTERs (nếu cần) ===
    public void setQuantity(int quantity) { this.quantity = Math.max(1, quantity); }
    public void setPrice(double price) { this.price = price; }

    // Tổng tiền của dòng
    public double getLineTotal() {
        return price * quantity;
    }

    // Gộp số lượng khi cùng productId
    public void increase(int addQty) {
        this.quantity = Math.max(1, this.quantity + Math.max(1, addQty));
    }
}
