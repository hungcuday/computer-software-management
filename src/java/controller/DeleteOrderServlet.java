package controller;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/admin/orders/delete")
public class DeleteOrderServlet extends HttpServlet {

    private static final String URL  =
        "jdbc:mysql://localhost:3306/qlcuahangmaytinh?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASS = "";

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        int orderId = Integer.parseInt(req.getParameter("orderId"));

        try (Connection conn = DriverManager.getConnection(URL, USER, PASS)) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps1 = conn.prepareStatement("DELETE FROM order_details WHERE order_id=?");
                 PreparedStatement ps2 = conn.prepareStatement("DELETE FROM orders WHERE order_id=?")) {
                ps1.setInt(1, orderId);
                ps1.executeUpdate();

                ps2.setInt(1, orderId);
                ps2.executeUpdate();

                conn.commit();
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }

        String back = req.getContextPath() + "/admin/orders";
        String q = req.getParameter("q");
        if (q != null && !q.isBlank()) back += "?q=" + q;
        resp.sendRedirect(back);
    }
}
