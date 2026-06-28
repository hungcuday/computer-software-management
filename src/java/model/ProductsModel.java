package model;

import Entity.Product;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.math.BigDecimal; 

/** DAO cho bảng products. Triển khai AutoCloseable để dùng try-with-resources. */
public class ProductsModel implements AutoCloseable {
    private final ketnoi kn;

    public ProductsModel() throws SQLException, ClassNotFoundException {
        
        kn = new ketnoi(); 
    }

    /** Map 1 dòng ResultSet -> Product */
    private Product mapRow(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setProductId(rs.getInt("product_id"));
        p.setProductName(rs.getString("product_name"));
        p.setDescription(rs.getString("description"));
        p.setPrice(rs.getBigDecimal("price"));
        p.setStockQuantity(rs.getInt("stock_quantity"));
        p.setCategory(rs.getString("category"));
        p.setBrand(rs.getString("brand"));
        p.setManufacturer(rs.getString("manufacturer"));
        p.setImage(rs.getString("image"));
        return p;
    }

    
    public List<Product> findAll() throws SQLException {
        String sql =
            "SELECT product_id, product_name, description, price, stock_quantity, " +
            "       category, brand, manufacturer, image " +
            "FROM products ORDER BY product_id DESC";
        try (PreparedStatement ps = kn.getConnection().prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            List<Product> list = new ArrayList<>();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
            return list;
        }
    }

    /** Lấy chi tiết theo id */
    public Product findById(int id) throws SQLException {
        String sql =
            "SELECT product_id, product_name, description, price, stock_quantity, " +
            "       category, brand, manufacturer, image " +
            "FROM products WHERE product_id = ?";
        try (PreparedStatement ps = kn.getConnection().prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    // ------------------------------------------------------------------
    //             TRIỂN KHAI CHỨC NĂNG CRUD
    // ------------------------------------------------------------------

    /** Thêm sản phẩm mới vào DB */
    public boolean addProduct(Product p) throws SQLException {
        String sql =
            "INSERT INTO products (product_name, description, price, stock_quantity, category, brand, manufacturer, image) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (PreparedStatement ps = kn.getConnection().prepareStatement(sql)) {
            ps.setString(1, p.getProductName());
            ps.setString(2, p.getDescription());
            ps.setBigDecimal(3, p.getPrice());
            ps.setInt(4, p.getStockQuantity());
            ps.setString(5, p.getCategory());
            ps.setString(6, p.getBrand());
            ps.setString(7, p.getManufacturer());
            ps.setString(8, p.getImage());
            
            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
        }
    }

    /** Cập nhật thông tin sản phẩm */
    public boolean updateProduct(Product p) throws SQLException {
        String sql =
            "UPDATE products SET product_name = ?, description = ?, price = ?, stock_quantity = ?, " +
            "category = ?, brand = ?, manufacturer = ?, image = ? " +
            "WHERE product_id = ?";
        
        try (PreparedStatement ps = kn.getConnection().prepareStatement(sql)) {
            ps.setString(1, p.getProductName());
            ps.setString(2, p.getDescription());
            ps.setBigDecimal(3, p.getPrice());
            ps.setInt(4, p.getStockQuantity());
            ps.setString(5, p.getCategory());
            ps.setString(6, p.getBrand());
            ps.setString(7, p.getManufacturer());
            ps.setString(8, p.getImage());
            ps.setInt(9, p.getProductId());
            
            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
        }
    }

    /** Xóa sản phẩm theo ID */
    public boolean deleteProduct(int id) throws SQLException {
        String sql = "DELETE FROM products WHERE product_id = ?";
        
        try (PreparedStatement ps = kn.getConnection().prepareStatement(sql)) {
            ps.setInt(1, id);
            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
        }
    }

    // ------------------------------------------------------------------
    //             CHỨC NĂNG: CẬP NHẬT TỒN KHO
    // ------------------------------------------------------------------

    /** Cập nhật số lượng tồn kho của sản phẩm (dùng số âm để giảm). */
   // Trong model/ProductsModel.java

/** Cập nhật số lượng tồn kho của sản phẩm (dùng số âm để giảm). */
// Trong model/ProductsModel.java

/** Cập nhật số lượng tồn kho của sản phẩm (dùng số âm để giảm). */
public boolean updateStockQuantity(int productId, int delta) throws SQLException {
    
    // ⭐ ĐÃ SỬA: Thêm KHOẢNG TRẮNG sau dấu ? đầu tiên.
   String sql = "UPDATE products SET stock_quantity = stock_quantity + ? " + "WHERE product_id = ?";
    
    try (PreparedStatement ps = kn.getConnection().prepareStatement(sql)) {
        
        // delta là số âm (số lượng đã bán)
        ps.setInt(1, delta); 
        ps.setInt(2, productId);
        
        int rowsAffected = ps.executeUpdate();
        return rowsAffected > 0;
        
    } catch (Exception e) {
        // In lỗi ra console để kiểm tra kết nối DB
        System.err.println("FATAL SQL ERROR IN UPDATE STOCK: " + e.getMessage());
        e.printStackTrace();
        throw e;
    }
}

    // ------------------------------------------------------------------
    // ⭐ PHẦN ĐÃ SỬA LỖI: TRIỂN KHAI HÀM CHO TRANG ADMIN
    // ------------------------------------------------------------------
    
    /** Lấy toàn bộ sản phẩm cho Admin (mới nhất trước). Đã khắc phục lỗi trả về rỗng. */
    public List<Product> findAllAdmin() throws SQLException {
        String sql =
            "SELECT product_id, product_name, description, price, stock_quantity, " +
            "       category, brand, manufacturer, image " +
            "FROM products ORDER BY product_id DESC";
            
        try (PreparedStatement ps = kn.getConnection().prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            List<Product> list = new ArrayList<>();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
            return list;
        }
    }

    /** Tìm kiếm sản phẩm cho Admin. Đã khắc phục lỗi trả về rỗng. */
    public List<Product> searchAdmin(String q) throws SQLException {
        String sql =
            "SELECT product_id, product_name, description, price, stock_quantity, " +
            "       category, brand, manufacturer, image " +
            "FROM products " +
            "WHERE product_name LIKE ? OR category LIKE ? OR brand LIKE ? OR manufacturer LIKE ? " + 
            "ORDER BY product_id DESC";
            
        try (PreparedStatement ps = kn.getConnection().prepareStatement(sql)) {
            String kw = "%" + q + "%"; 
            ps.setString(1, kw);
            ps.setString(2, kw);
            ps.setString(3, kw);
            ps.setString(4, kw);

            try (ResultSet rs = ps.executeQuery()) {
                List<Product> list = new ArrayList<>();
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
                return list;
            }
        }
    }

    // ------------------------------------------------------------------
    /** Đóng kết nối */
    @Override
    public void close() {
        try {
            if (kn != null) kn.close();
        } catch (Exception ignored) {}
    }
}