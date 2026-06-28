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
import java.math.BigDecimal; // IMPORT MỚI: Cần thiết để xử lý Price
import java.nio.file.Paths;

@WebServlet("/admin/products/edit")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2, // 2MB
    maxFileSize = 1024 * 1024 * 10,      // 10MB
    maxRequestSize = 1024 * 1024 * 50    // 50MB
)
public class EditProductAdminServlet extends HttpServlet {

    private static final int ADMIN_ROLE = 1;
    private static final String UPLOAD_DIRECTORY = "/anhthuchanh";

    // Hiển thị form chỉnh sửa sản phẩm
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = (User) req.getSession().getAttribute("currentUser");
        if (user == null || user.getRole() != ADMIN_ROLE) {
            req.getSession().setAttribute("error", "Bạn không có quyền truy cập trang này.");
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        
        String productIdStr = req.getParameter("id");
        if (productIdStr == null) {
            resp.sendRedirect(req.getContextPath() + "/admin/products");
            return;
        }
        
        try (ProductsModel dao = new ProductsModel()) {
            int productId = Integer.parseInt(productIdStr);
            Product product = dao.findById(productId);
            
            req.setAttribute("product", product);
            req.getRequestDispatcher("/product_edit_admin.jsp").forward(req, resp);
            
        } catch (NumberFormatException e) {
            req.getSession().setAttribute("error", "ID sản phẩm không hợp lệ.");
            resp.sendRedirect(req.getContextPath() + "/admin/products");
        } catch (Exception e) {
            req.getSession().setAttribute("error", "Lỗi khi tải dữ liệu sản phẩm: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/admin/products");
        }
    }

    // Xử lý việc cập nhật sản phẩm
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        User user = (User) req.getSession().getAttribute("currentUser");
        if (user == null || user.getRole() != ADMIN_ROLE) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // Lấy dữ liệu từ form
        String productIdStr = req.getParameter("productId");
        String productName = req.getParameter("productName");
        String category = req.getParameter("category");
        String description = req.getParameter("description");
        String brand = req.getParameter("brand");           // THÊM: Lấy Brand
        String manufacturer = req.getParameter("manufacturer"); // THÊM: Lấy Manufacturer
        String priceStr = req.getParameter("price");
        String stockStr = req.getParameter("stockQuantity");
        String currentImage = req.getParameter("currentImage");
        
        String imageFileName = currentImage; // Mặc định giữ lại tên ảnh cũ

        try {
            int productId = Integer.parseInt(productIdStr);
            
            // SỬA LỖI: Chuyển đổi String sang BigDecimal
            BigDecimal price = new BigDecimal(priceStr); 
            
            int stockQuantity = Integer.parseInt(stockStr);
            
            // 1. Xử lý upload file ảnh mới (nếu có)
            Part filePart = req.getPart("imageFile");
            if (filePart != null && filePart.getSize() > 0 && filePart.getSubmittedFileName() != null && !filePart.getSubmittedFileName().isEmpty()) {
                String header = filePart.getHeader("content-disposition");
                imageFileName = Paths.get(header.substring(header.lastIndexOf("filename=") + 10, header.length() - 1)).getFileName().toString();
                
                String uploadPath = getServletContext().getRealPath(UPLOAD_DIRECTORY);
                
                // Ghi file mới vào thư mục
                filePart.write(uploadPath + File.separator + imageFileName);
                
                // Xóa ảnh cũ
                if (currentImage != null && !currentImage.isEmpty() && !currentImage.equals(imageFileName)) {
                    File oldFile = new File(uploadPath + File.separator + currentImage);
                    if (oldFile.exists()) {
                        oldFile.delete(); 
                    }
                }
            }

            // 2. Tạo đối tượng Product để cập nhật
            Product updatedProduct = new Product();
            updatedProduct.setProductId(productId);
            updatedProduct.setProductName(productName);
            updatedProduct.setCategory(category);
            updatedProduct.setDescription(description);
            updatedProduct.setBrand(brand);             // THÊM: Gán Brand
            updatedProduct.setManufacturer(manufacturer); // THÊM: Gán Manufacturer
            updatedProduct.setPrice(price); // Gán giá trị BigDecimal đã sửa
            updatedProduct.setStockQuantity(stockQuantity);
            updatedProduct.setImage(imageFileName);

            // 3. Gọi Model để cập nhật DB
            try (ProductsModel dao = new ProductsModel()) {
                dao.updateProduct(updatedProduct);
                req.getSession().setAttribute("success", "Cập nhật sản phẩm **" + productName + "** thành công!");
                resp.sendRedirect(req.getContextPath() + "/admin/products");
            }

        } catch (NumberFormatException e) {
            req.getSession().setAttribute("error", "Dữ liệu ID, Giá Bán hoặc Tồn Kho không hợp lệ. Vui lòng nhập số.");
            resp.sendRedirect(req.getContextPath() + "/admin/products/edit?id=" + productIdStr);
        } catch (Exception e) {
            req.getSession().setAttribute("error", "Lỗi khi cập nhật sản phẩm: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/admin/products/edit?id=" + productIdStr);
        }
    }
}