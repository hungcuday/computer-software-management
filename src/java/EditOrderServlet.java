

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/admin/orders/edit")
public class EditOrderServlet extends HttpServlet {

    private static final String URL  =
        "jdbc:mysql://localhost:3306/qlcuahangmaytinh?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASS = "";

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        int    orderId = Integer.parseInt(req.getParameter("orderId"));
        String name    = req.getParameter("name");
        String tel     = req.getParameter("tel");
        String address = req.getParameter("address");
        String status  = req.getParameter("status"); // vẫn cho phép đổi trạng thái
        String totalSt = req.getParameter("total");  // nếu muốn cho phép sửa tổng
        Double total   = null;
        try { if (totalSt != null && !totalSt.isBlank()) total = Double.valueOf(totalSt); } catch (Exception ignore){}

        StringBuilder sql = new StringBuilder("UPDATE orders SET name=?, tel=?, address=?, status=?");
        if (total != null) sql.append(", total=?");
        sql.append(" WHERE order_id=?");

        try (Connection conn = DriverManager.getConnection(URL, USER, PASS);
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            int idx = 1;
            ps.setString(idx++, name);
            ps.setString(idx++, tel);
            ps.setString(idx++, address);
            ps.setString(idx++, status);
            if (total != null) ps.setDouble(idx++, total);
            ps.setInt(idx, orderId);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new ServletException(e);
        }

        String back = req.getContextPath() + "/admin/orders";
        String q = req.getParameter("q");
        if (q != null && !q.isBlank()) back += "?q=" + q;
        resp.sendRedirect(back);
    }
}
