package controller;

import Entity.Product;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.ProductsModel;

import java.io.IOException;
import java.sql.SQLException;
import java.util.*;

@WebServlet("/accessories") // hoặc đổi thành /linh-kien
public class AccessoryListServlet extends HttpServlet {

    // CHỈ những category này mới được coi là LINH KIỆN (theo DB bạn chụp)
    private static final Set<String> COMPONENTS = Set.of(
            "gpu",        // Card đồ họa
            "storage",    // SSD/HDD
            "psu",        // Nguồn
            "case"        // Vỏ máy
            // Thêm nếu sau này có: "cpu","ram","mainboard","cooler","fan",...
    );

    private static boolean isComponent(String category) {
        if (category == null) return false;
        String c = category.trim().toLowerCase();
        // khớp chính xác + một ít từ khóa dự phòng
        return COMPONENTS.contains(c)
                || c.contains("gpu") || c.contains("vga")
                || c.contains("ssd") || c.contains("hdd")
                || c.contains("psu") || c.contains("power")
                || c.equals("case");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        try (ProductsModel dao = new ProductsModel()) {
            List<Product> all = dao.findAll();
            List<Product> components = new ArrayList<>();

            for (Product p : all) {
                if (isComponent(p.getCategory())) {
                    components.add(p);
                }
            }

            // sắp xếp mới nhất trước (tùy bạn)
            components.sort(Comparator.comparing(Product::getProductId).reversed());

            // JSP hiện đang lặp 'accessories' → gán theo tên đó cho đỡ sửa JSP
            req.setAttribute("accessories", components);
            req.getRequestDispatcher("/linhkien.jsp").forward(req, resp);

        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }
}
