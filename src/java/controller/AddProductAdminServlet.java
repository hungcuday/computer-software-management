package controller;

import Entity.Product;
import Entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import model.ProductsModel;

import java.io.File;
import java.io.IOException;
import java.math.BigDecimal;
import java.nio.file.Paths;

@WebServlet("/admin/products/add")
@MultipartConfig(
        fileSizeThreshold = 2 * 1024 * 1024,   // 2MB
        maxFileSize = 10 * 1024 * 1024,        // 10MB
        maxRequestSize = 50 * 1024 * 1024      // 50MB
)
public class AddProductAdminServlet extends HttpServlet {

    private static final int ADMIN_ROLE = 1;
    // Lưu ảnh vào thư mục /webapp/anhthuchanh
    private static final String UPLOAD_DIRECTORY = "/anhthuchanh";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = (User) req.getSession().getAttribute("currentUser");
        if (user == null || user.getRole() != ADMIN_ROLE) {
            req.getSession().setAttribute("error", "Bạn không có quyền truy cập trang này.");
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        req.getRequestDispatcher("/product_add_admin.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        User user = (User) req.getSession().getAttribute("currentUser");
        if (user == null || user.getRole() != ADMIN_ROLE) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // --- Lấy dữ liệu form
        String productName  = trim(req.getParameter("productName"));
        String category     = trim(req.getParameter("category"));
        String description  = trim(req.getParameter("description"));
        String brand        = trim(req.getParameter("brand"));
        String manufacturer = trim(req.getParameter("manufacturer"));
        String priceStr     = trim(req.getParameter("price"));
        String stockStr     = trim(req.getParameter("stockQuantity"));

        // Validate cơ bản
        if (isBlank(productName) || isBlank(priceStr) || isBlank(stockStr)) {
            req.getSession().setAttribute("error", "Vui lòng nhập đầy đủ: Tên sản phẩm, Giá bán, Số lượng tồn.");
            resp.sendRedirect(req.getContextPath() + "/admin/products/add");
            return;
        }

        String imageFileName;

        try {
            // --- 1) Upload file ảnh (dùng API chuẩn)
            Part filePart = req.getPart("imageFile");
            if (filePart == null || filePart.getSize() == 0) {
                req.getSession().setAttribute("error", "Vui lòng chọn ảnh sản phẩm.");
                resp.sendRedirect(req.getContextPath() + "/admin/products/add");
                return;
            }

            imageFileName = Paths.get(filePart.getSubmittedFileName())
                                 .getFileName().toString(); // tên file sạch
            // Tránh tên file rỗng hoặc lạ
            if (isBlank(imageFileName)) {
                req.getSession().setAttribute("error", "Tên file ảnh không hợp lệ.");
                resp.sendRedirect(req.getContextPath() + "/admin/products/add");
                return;
            }

            String uploadPath = getServletContext().getRealPath(UPLOAD_DIRECTORY);
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) uploadDir.mkdirs();

            File dest = new File(uploadDir, imageFileName);
            filePart.write(dest.getAbsolutePath());

            // --- 2) Parse số: chấp nhận nhập 35.990.000 hoặc 35,990,000
            BigDecimal price = new BigDecimal(priceStr.replace(".", "")
                                                      .replace(",", ""));
            int stockQuantity = Integer.parseInt(stockStr.trim());

            // --- 3) Tạo Product (không set product_id)
            Product p = new Product();
            p.setProductName(productName);
            p.setCategory(category);
            p.setDescription(description);
            p.setBrand(brand);
            p.setManufacturer(manufacturer);
            p.setPrice(price);
            p.setStockQuantity(stockQuantity);
            p.setImage(imageFileName);

            // --- 4) Gọi Model để thêm vào DB
            try (ProductsModel dao = new ProductsModel()) {
                boolean ok = dao.addProduct(p); // addProduct phải KHÔNG chèn product_id
                if (ok) {
                    req.getSession().setAttribute("success", "Thêm sản phẩm \"" + productName + "\" thành công!");
                    resp.sendRedirect(req.getContextPath() + "/admin/products");
                } else {
                    req.getSession().setAttribute("error", "Không thể thêm sản phẩm. Vui lòng thử lại.");
                    resp.sendRedirect(req.getContextPath() + "/admin/products/add");
                }
            }

        } catch (NumberFormatException e) {
            req.getSession().setAttribute("error", "Giá bán hoặc Số lượng không hợp lệ.");
            resp.sendRedirect(req.getContextPath() + "/admin/products/add");
        } catch (Exception e) {
            // Lỗi này từng hiển thị: Field 'product_id' doesn't have a default value
            // Nếu còn gặp lại -> kiểm tra lại câu INSERT của ProductsModel và đúng DB.
            req.getSession().setAttribute("error", "Lỗi khi thêm sản phẩm: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/admin/products/add");
        }
    }

    private static boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }

    private static String trim(String s) {
        return s == null ? null : s.trim();
    }
}
