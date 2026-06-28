package Entity;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Collection; 
import Entity.CartItem; 

public class Cart {
    private Map<Integer, CartItem> items = new LinkedHashMap<>();

    // === Getter/Setter ===
    public Map<Integer, CartItem> getItems() {
        return items;
    }

    public void setItems(Map<Integer, CartItem> items) {
        this.items = items;
    }
    
    /**
     * Phương thức trả về Collection các CartItem (dùng cho vòng lặp)
     */
    public Collection<CartItem> getItemList() {
        return items.values();
    }
    
    // Phương thức cần thiết để CartServlet hoạt động
    public Collection<CartItem> getCartItems() {
        return items.values();
    }

    /**
     * Lấy số lượng hiện tại của một sản phẩm cụ thể trong giỏ hàng.
     * @param id Product ID
     * @return Số lượng sản phẩm có trong giỏ, trả về 0 nếu không tìm thấy.
     */
    public int getQuantity(int id) {
        CartItem item = items.get(id); 
        return (item != null) ? item.getQuantity() : 0;
    }

    // === Thêm sản phẩm vào giỏ ===
    public void add(CartItem item) {
        if (items.containsKey(item.getProductId())) {
            // Giữ nguyên: Đảm bảo CartItem có increase(int)
            items.get(item.getProductId()).increase(item.getQuantity()); 
        } else {
            items.put(item.getProductId(), item);
        }
    }

    // === Xóa sản phẩm ===
    public void remove(int productId) {
        items.remove(productId);
    }

    // === Kiểm tra giỏ trống ===
    public boolean isEmpty() {
        return items == null || items.isEmpty();
    }

    // === Tổng số lượng sản phẩm ===
    public int getTotalQuantity() {
        int total = 0;
        for (CartItem it : items.values()) {
            total += it.getQuantity();
        }
        return total;
    }

    // === Tổng tiền ===
    public double getTotalAmount() {
        double sum = 0;
        for (CartItem it : items.values()) {
            // Giả định CartItem có getPrice() và getQuantity()
            sum += it.getPrice() * it.getQuantity(); 
        }
        return sum;
    }

    // === Xóa toàn bộ giỏ ===
    public void clear() {
        items.clear();
    }
    
    public void updateQuantity(int productId, int newQuantity) {
    // ...
    CartItem item = items.get(productId); // Lấy item

    if (item != null) {
        item.setQuantity(newQuantity); // Nếu 'item' là null, lỗi sẽ xảy ra NGAY TRƯỚC dòng này
    }
}
}