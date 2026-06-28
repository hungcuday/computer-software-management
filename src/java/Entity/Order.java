package Entity;

import java.sql.Timestamp;

public class Order {
    private int orderId;
    private int userId;
    private double total; // Tên thuộc tính trong Entity
    private Timestamp orderDate;
    private String name;
    private String tel;
    private String address;
    private String status;
    private String paymentMethod; // <-- ĐÃ THÊM

    // --- Getters ---
    public int getOrderId() { return orderId; }
    public int getUserId() { return userId; }
    public double getTotal() { return total; }
    public Timestamp getOrderDate() { return orderDate; }
    public String getName() { return name; }
    public String getTel() { return tel; }
    public String getAddress() { return address; }
    public String getStatus() { return status; }
    public String getPaymentMethod() { return paymentMethod; } // <-- GETTER MỚI

    // --- Setters ---
    public void setOrderId(int orderId) { this.orderId = orderId; }
    public void setUserId(int userId) { this.userId = userId; }
    public void setTotal(double total) { this.total = total; } // <-- ĐÃ ĐỔI TỪ setTotalAmount
    public void setOrderDate(Timestamp orderDate) { this.orderDate = orderDate; }
    public void setName(String name) { this.name = name; }
    public void setTel(String tel) { this.tel = tel; }
    public void setAddress(String address) { this.address = address; }
    public void setStatus(String status) { this.status = status; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; } // <-- SETTER MỚI
}