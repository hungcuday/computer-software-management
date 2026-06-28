package controller;

import Entity.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.ProductsModel;

import java.io.IOException;

@WebServlet("/admin/products/delete")
public class DeleteProductAdminServlet extends HttpServlet {

    private static final int ADMIN_ROLE = 1;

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
        
        if (productIdStr == null || productIdStr.isEmpty()) {
            req.getSession().setAttribute("error", "Không tìm thấy ID sản phẩm để xóa.");
            resp.sendRedirect(req.getContextPath() + "/admin/products");
            return;
        }

        try (ProductsModel dao = new ProductsModel()) {
            int productId = Integer.parseInt(productIdStr);
            
            // (Tùy chọn) Lấy tên sản phẩm để thông báo
            String productName = dao.findById(productId).getProductName(); 

            boolean success = dao.deleteProduct(productId); // Cần method deleteProduct(int id)

            if (success) {
                // (Tùy chọn) Bạn nên xóa luôn file ảnh vật lý nếu cần
                req.getSession().setAttribute("success", "Xóa sản phẩm **" + productName + "** (ID: " + productId + ") thành công!");
            } else {
                req.getSession().setAttribute("error", "Không tìm thấy hoặc không thể xóa sản phẩm có ID: " + productId);
            }
            
        } catch (NumberFormatException e) {
            req.getSession().setAttribute("error", "ID sản phẩm không hợp lệ.");
        } catch (Exception e) {
            req.getSession().setAttribute("error", "Lỗi khi xóa sản phẩm: " + e.getMessage());
        } finally {
            resp.sendRedirect(req.getContextPath() + "/admin/products");
        }
    }
}