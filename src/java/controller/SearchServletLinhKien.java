package controller;

import Entity.Product;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;


import model.ketnoi;

@WebServlet("/search-linh-kien")  // GIỮ NGUYÊN: form trong JSP gọi /search
public class SearchServletLinhKien extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String keyword = req.getParameter("q");
        if (keyword == null) keyword = "";
        keyword = keyword.trim();

        List<Product> list = new ArrayList<>();

        // KHÔNG dùng is_accessory vì bảng không có cột này
        String sql = """
            SELECT product_id, product_name, price, image, brand, manufacturer, category, stock_quantity
            FROM products
            WHERE LOWER(product_name) LIKE ?
            ORDER BY product_id DESC
        """;

        try (ketnoi kn = new ketnoi();
             PreparedStatement ps = kn.getConnection().prepareStatement(sql)) {
            ps.setString(1, "%" + keyword.toLowerCase() + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Product p = new Product();
                    p.setProductId(rs.getInt("product_id"));
                    p.setProductName(rs.getString("product_name"));
                    try { p.setPrice(rs.getBigDecimal("price")); }
                    catch (Exception ignore) { p.setPrice(BigDecimal.valueOf(rs.getDouble("price"))); }
                    p.setImage(rs.getString("image"));
                    p.setBrand(rs.getString("brand"));
                    p.setManufacturer(rs.getString("manufacturer"));
                    p.setCategory(rs.getString("category"));
                    p.setStockQuantity(rs.getInt("stock_quantity"));
                    list.add(p);
                }
            }
        } catch (Exception e) {
            // Nếu lỗi DB, trả về 500 để dễ thấy lỗi thật
            throw new ServletException("Search query failed: " + e.getMessage(), e);
        }

        req.setAttribute("accessories", list);
        req.setAttribute("peripherals", list); // để JSP nào cũng nhận được
        req.setAttribute("q", keyword);
        req.setAttribute("keyword", keyword);

        // ----- TÌM ĐÚNG FILE JSP ĐỂ FORWARD -----
        String[] candidates = {
            "/linhkien.jsp",
            "/phu-kien.jsp",
            "/danhsachsanpham.jsp"   // bạn có file này
        };
        String target = null;
        for (String path : candidates) {
            if (getServletContext().getResource(path) != null) {
                target = path;
                break;
            }
        }

        if (target != null) {
            req.getRequestDispatcher(target).forward(req, resp);
            return;
        }

        // ----- FALLBACK: render HTML đơn giản (đảm bảo không 404) -----
        resp.setContentType("text/html; charset=UTF-8");
        PrintWriter out = resp.getWriter();
        out.println("<!doctype html><meta charset='utf-8'><title>Kết quả tìm kiếm</title>");
        out.println("<h2>Kết quả cho: " + keyword + " (" + list.size() + " sản phẩm)</h2>");
        out.println("<ul style='font-family:Arial'>");
        for (Product p : list) {
            out.println("<li>" + p.getProductId() + " - " + p.getProductName() + " - " + p.getPrice() + "</li>");
        }
        out.println("</ul>");
    }
}
