package controller;

import Entity.Product;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.ProductsModel;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/products")
public class ProductListServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        try (ProductsModel dao = new ProductsModel()) {
            // 🔹 Lấy toàn bộ sản phẩm từ DB
            List<Product> list = dao.findAll();

            // 🔹 Lưu vào context để servlet Search có thể dùng mà không cần query lại DB
            getServletContext().setAttribute("PRODUCTS_CACHE", list);

            // 🔹 Hiển thị danh sách trên JSP
            req.setAttribute("products", list);
            req.getRequestDispatcher("danhsachsanpham.jsp").forward(req, resp);

        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException(e);
        }
    }
}
