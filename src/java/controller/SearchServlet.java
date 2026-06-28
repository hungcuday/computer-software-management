package controller;

import Entity.Product;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

/**
 * SearchServlet — tìm kiếm sản phẩm theo tên, không truy vấn DB.
 * Lọc danh sách PRODUCTS_CACHE đã được lưu trong ProductListServlet.
 */
@WebServlet("/search")
public class SearchServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding(StandardCharsets.UTF_8.name());
        resp.setCharacterEncoding(StandardCharsets.UTF_8.name());

        // Lấy từ khóa từ thanh tìm kiếm
        String keyword = req.getParameter("q");
        if (keyword == null) keyword = "";
        keyword = keyword.trim().toLowerCase();

        // Lấy danh sách sản phẩm đã cache trong bộ nhớ
        @SuppressWarnings("unchecked")
        List<Product> all = (List<Product>) getServletContext().getAttribute("PRODUCTS_CACHE");

        List<Product> results = new ArrayList<>();

        if (all != null && !keyword.isEmpty()) {
            for (Product p : all) {
                if (p.getProductName() != null &&
                    p.getProductName().toLowerCase().contains(keyword)) {
                    results.add(p);
                }
            }
        }

        // Nếu người dùng không nhập gì → hiển thị tất cả
        if (keyword.isEmpty() && all != null) {
            results = all;
        }

        // Gửi dữ liệu sang JSP hiển thị
        req.setAttribute("products", results);
        req.setAttribute("keyword", keyword);

        req.getRequestDispatcher("danhsachsanpham.jsp").forward(req, resp);
    }
}
