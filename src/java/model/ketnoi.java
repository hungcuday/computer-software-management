    package model;

    import java.sql.Connection;
    import java.sql.DriverManager;
    import java.sql.SQLException;

    public class ketnoi implements AutoCloseable {
        private Connection conn;

        public ketnoi() throws SQLException, ClassNotFoundException {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String url = "jdbc:mysql://localhost:3306/qlcuahangmaytinh?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Bangkok";
            conn = DriverManager.getConnection(url, "root", "");
        }

        public Connection getConnection() {
            return conn;
        }

        @Override
        public void close() {
            try {
                if (conn != null && !conn.isClosed()) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
