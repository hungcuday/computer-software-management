package Entity;

/**
 * Lớp Entity đại diện cho bảng 'users' trong cơ sở dữ liệu.
 */
public class User {
    
    // --- Thuộc tính ---
    private int userId;
    private String username;
    private String password; 
    private String email;
    private String fullName;
    private int role; // 1 = Admin, 0 = User thường
    
    // 📢 BỔ SUNG CÁC TRƯỜNG CẦN THIẾT CHO CHECKOUT JSP:
    private String tel;     // <-- KHẮC PHỤC LỖI: Property [tel] not found
    private String address; // <-- KHẮC PHỤC LỖI: Property [address] not found (Giả định)
    
    // Constructor 1: Mặc định. Khởi tạo Role mặc định là 0.
    public User() {
        this.role = 0; 
    }
    
    // Constructor 2: Đầy đủ (Thêm tel và address). Dùng khi ĐỌC dữ liệu từ DB.
    public User(int userId, String username, String password, String email, 
                String fullName, String tel, String address, int role) {
        this.userId = userId;
        this.username = username;
        this.password = password;
        this.email = email;
        this.fullName = fullName;
        this.tel = tel; 
        this.address = address;
        this.role = role;
    }
    
    // Constructor 3: Tạo mới (Thêm tel và address). Dùng khi TẠO người dùng mới (không cần userId, role mặc định là 0).
    public User(String username, String password, String email, 
                String fullName, String tel, String address) {
        this.username = username;
        this.password = password;
        this.email = email;
        this.fullName = fullName;
        this.tel = tel; 
        this.address = address;
        this.role = 0; 
    }

    // --- Getters and Setters ---

    // Các Getters/Setters cũ: (Giữ nguyên)
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public int getRole() { return role; }
    public void setRole(int role) { this.role = role; }
    
    // 📢 GETTER và SETTER MỚI (Khắc phục lỗi)
    
    /**
     * Getter cho thuộc tính 'tel'. Được gọi bởi EL: ${user.tel}
     */
    public String getTel() {
        return tel;
    }

    public void setTel(String tel) {
        this.tel = tel;
    }
    
    /**
     * Getter cho thuộc tính 'address'. Được gọi bởi EL: ${user.address}
     */
    public String getAddress() {
        return address;
    }

    public void setAddress(String address) {
        this.address = address;
    }
    
    // --- Phương thức toString (Cập nhật để hiển thị đầy đủ thông tin giao hàng) ---
    @Override
    public String toString() {
        return "User{" +
                "userId=" + userId +
                ", username='" + username + '\'' +
                ", email='" + email + '\'' +
                ", fullName='" + fullName + '\'' +
                ", tel='" + tel + '\'' +
                ", address='" + address + '\'' +
                ", role=" + role +
                '}';
    }
}