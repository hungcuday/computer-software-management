package controller;

import Entity.User;
import Entity.Product;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.ProductsModel;
import java.io.IOException;
import java.util.List;
import java.util.ArrayList; // Đảm bảo import này nếu cần

@WebServlet("/admin/products")
public class ProductListAdminServlet extends HttpServlet {

    private static final int ADMIN_ROLE = 1;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Đảm bảo tiếng Việt cho tham số q
        req.setCharacterEncoding("UTF-8");

        // --- 1. KIỂM TRA QUYỀN ADMIN ---
        Entity.User user = (Entity.User) req.getSession().getAttribute("currentUser");
        if (user == null || user.getRole() != ADMIN_ROLE) {
            req.getSession().setAttribute("error", "Bạn không có quyền truy cập trang này.");
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // --- 2. XỬ LÝ TÌM KIẾM VÀ TRUY VẤN DB ---
        String q = req.getParameter("q");
        if (q != null) q = q.trim();

        // Sử dụng try-with-resources (yêu cầu ProductsModel implements AutoCloseable)
        try (model.ProductsModel dao = new model.ProductsModel()) {
            java.util.List<Entity.Product> productList = new java.util.ArrayList<>();

            if (q != null && !q.isEmpty()) {
                // Nếu nhập số nguyên -> tìm theo ID
                try {
                    int id = Integer.parseInt(q);
                    Entity.Product p = dao.findById(id);
                    if (p != null) {
                        productList.add(p);
                    }
                } catch (NumberFormatException e) {
                    // Không phải số → tìm theo tên, danh mục, hãng, NSX
                    productList = dao.searchAdmin(q); // Gọi phương thức tìm kiếm đã sửa
                }
            } else {
                // Nếu không nhập gì → lấy toàn bộ
                productList = dao.findAllAdmin(); // Gọi phương thức lấy toàn bộ đã sửa
            }

            // --- 3. GỬI DỮ LIỆU SANG JSP ---
            req.setAttribute("productList", productList);
            req.setAttribute("q", q);

            // Forward tới trang JSP hiển thị
            req.getRequestDispatcher("/product_list_admin.jsp").forward(req, resp);

        } catch (Exception e) {
            // Log lỗi kết nối DB hoặc lỗi trong Model
            e.printStackTrace(); 
            req.getSession().setAttribute("error", "Lỗi khi tải dữ liệu sản phẩm: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/admin");
        }
    }
}