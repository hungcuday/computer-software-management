package model;

import Entity.Product;

import java.sql.*;
import java.util.*;

public class SanPhamModel implements AutoCloseable {
    private final ketnoi kn;

    public SanPhamModel() throws SQLException, ClassNotFoundException {
        kn = new ketnoi();
    }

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

    public Product findById(int id) throws SQLException {
        String sql = "SELECT * FROM products WHERE product_id = ?";
        try (PreparedStatement ps = kn.getConnection().prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public List<Product> related(int productId, String category, String brand, int limit) throws SQLException {
        StringBuilder sql = new StringBuilder("SELECT * FROM products WHERE product_id <> ?");
        List<Object> params = new ArrayList<>();
        params.add(productId);

        boolean hasCategory = category != null && !category.isBlank();
        boolean hasBrand = brand != null && !brand.isBlank();

        if (hasCategory || hasBrand) {
            sql.append(" AND (");
            boolean first = true;
            if (hasCategory) {
                sql.append("category = ?");
                params.add(category);
                first = false;
            }
            if (hasBrand) {
                if (!first) sql.append(" OR ");
                sql.append("brand = ?");
                params.add(brand);
            }
            sql.append(")");
        }

        sql.append(" ORDER BY product_id DESC LIMIT ?");
        params.add(limit);

        try (PreparedStatement ps = kn.getConnection().prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            List<Product> list = new ArrayList<>();
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
            return list;
        }
    }

    @Override
    public void close() {
        try { kn.close(); } catch (Exception ignored) {}
    }
}
