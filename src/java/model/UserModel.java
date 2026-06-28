package model;

import Entity.User;

import utils.PasswordUtils;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/** DAO cho bảng users (dùng PBKDF2-SHA256) */
public class UserModel implements AutoCloseable {
    private final ketnoi kn;
    private final Connection conn;

    public UserModel() throws SQLException, ClassNotFoundException {
        kn = new ketnoi();
        conn = kn.getConnection();
    }

    /* ================== CREATE (Đăng ký) ================== */
    public boolean create(String username, String password, String email, String fullName) throws SQLException {
        String hashedPassword = PasswordUtils.hash(password); // 🔐 băm trước khi lưu
        String sql = "INSERT INTO users(username, password, email, full_name, role) VALUES(?,?,?,?,0)";
        try (PreparedStatement st = conn.prepareStatement(sql)) {
            st.setString(1, username);
            st.setString(2, hashedPassword);
            st.setString(3, email);
            st.setString(4, fullName);
            return st.executeUpdate() > 0;
        }
    }

    /* ================== AUTHENTICATE (Đăng nhập) ================== */
    public User authenticate(String username, String password) throws SQLException {
    String sql = "SELECT user_id, username, password, email, full_name, role FROM users WHERE username=?";
    try (PreparedStatement st = conn.prepareStatement(sql)) {
        st.setString(1, username);
        try (ResultSet rs = st.executeQuery()) {
            if (!rs.next()) return null;

            int uid = rs.getInt("user_id");
            String stored = rs.getString("password");
            boolean isHashed = stored != null && stored.chars().filter(ch -> ch == ':').count() == 2;

            boolean ok;
            if (isHashed) {
                ok = PasswordUtils.verify(password, stored); // hash verify
            } else {
                ok = password != null && password.equals(stored); // legacy plaintext
                // Nếu đúng với plaintext => migrate sang hash
                if (ok) {
                    String newHash = PasswordUtils.hash(password);
                    try (PreparedStatement up = conn.prepareStatement(
                            "UPDATE users SET password=? WHERE user_id=?")) {
                        up.setString(1, newHash);
                        up.setInt(2, uid);
                        up.executeUpdate();
                    } catch (SQLException ignore) {}
                }
            }

            if (!ok) return null;

            User u = new User();
            u.setUserId(uid);
            u.setUsername(rs.getString("username"));
            u.setEmail(rs.getString("email"));
            u.setFullName(rs.getString("full_name"));
            u.setRole(rs.getInt("role"));
            return u;
        }
    }
}

    /* ================== READ ALL (không trả password) ================== */
    public List<User> getAllUsers() throws SQLException {
        List<User> list = new ArrayList<>();
        String sql = "SELECT user_id, username, email, full_name, role FROM users ORDER BY user_id ASC";
        try (PreparedStatement st = conn.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            while (rs.next()) {
                User u = new User();
                u.setUserId(rs.getInt("user_id"));
                u.setUsername(rs.getString("username"));
                u.setEmail(rs.getString("email"));
                u.setFullName(rs.getString("full_name"));
                u.setRole(rs.getInt("role"));
                list.add(u);
            }
        }
        return list;
    }
public List<User> searchByIdOrUsername(String keyword) throws SQLException {
    List<User> list = new ArrayList<>();
    String sql = "SELECT user_id, username, email, full_name, role FROM users " +
                 "WHERE CAST(user_id AS CHAR) LIKE ? OR username LIKE ? " +
                 "ORDER BY user_id ASC";
    try (PreparedStatement st = conn.prepareStatement(sql)) {
        String pattern = "%" + keyword + "%";
        st.setString(1, pattern);
        st.setString(2, pattern);
        try (ResultSet rs = st.executeQuery()) {
            while (rs.next()) {
                User u = new User();
                u.setUserId(rs.getInt("user_id"));
                u.setUsername(rs.getString("username"));
                u.setEmail(rs.getString("email"));
                u.setFullName(rs.getString("full_name"));
                u.setRole(rs.getInt("role"));
                list.add(u);
            }
        }
    }
    return list;
}

    /* ================== FIND BY ID (không trả password) ================== */
    public User findById(int userId) throws SQLException {
        String sql = "SELECT user_id, username, email, full_name, role FROM users WHERE user_id=?";
        try (PreparedStatement st = conn.prepareStatement(sql)) {
            st.setInt(1, userId);
            try (ResultSet rs = st.executeQuery()) {
                if (!rs.next()) return null;
                User u = new User();
                u.setUserId(rs.getInt("user_id"));
                u.setUsername(rs.getString("username"));
                u.setEmail(rs.getString("email"));
                u.setFullName(rs.getString("full_name"));
                u.setRole(rs.getInt("role"));
                return u;
            }
        }
    }

    /* ================== DELETE ================== */
    public boolean delete(int userId) throws SQLException {
        String sql = "DELETE FROM users WHERE user_id = ?";
        try (PreparedStatement st = conn.prepareStatement(sql)) {
            st.setInt(1, userId);
            return st.executeUpdate() > 0;
        }
    }

    /* ================== UPDATE (không sửa password) ================== */
    public boolean update(User user) throws SQLException {
        String sql = "UPDATE users SET username=?, email=?, full_name=?, role=? WHERE user_id=?";
        try (PreparedStatement st = conn.prepareStatement(sql)) {
            st.setString(1, user.getUsername());
            st.setString(2, user.getEmail());
            st.setString(3, user.getFullName());
            st.setInt(4, user.getRole());
            st.setInt(5, user.getUserId());
            return st.executeUpdate() > 0;
        }
    }

    /* ================== UPDATE PASSWORD (Reset/Đổi MK) ================== */
    public boolean updatePassword(int userId, String newPassword) throws SQLException {
        String hashed = PasswordUtils.hash(newPassword); // 🔐 băm lại
        String sql = "UPDATE users SET password=? WHERE user_id=?";
        try (PreparedStatement st = conn.prepareStatement(sql)) {
            st.setString(1, hashed);
            st.setInt(2, userId);
            return st.executeUpdate() > 0;
        }
    }

    /* ================== FIND BY USERNAME (dùng nội bộ) ================== */
    public User findByUsername(String username) throws SQLException {
        String sql = "SELECT user_id, username, email, full_name, role FROM users WHERE username=? LIMIT 1";
        try (PreparedStatement st = conn.prepareStatement(sql)) {
            st.setString(1, username);
            try (ResultSet rs = st.executeQuery()) {
                if (!rs.next()) return null;
                User u = new User();
                u.setUserId(rs.getInt("user_id"));
                u.setUsername(rs.getString("username"));
                u.setEmail(rs.getString("email"));
                u.setFullName(rs.getString("full_name"));
                u.setRole(rs.getInt("role"));
                return u;
            }
        }
    }

    public boolean existsUsername(String username) throws SQLException {
        String sql = "SELECT 1 FROM users WHERE username=? LIMIT 1";
        try (PreparedStatement st = conn.prepareStatement(sql)) {
            st.setString(1, username);
            try (ResultSet rs = st.executeQuery()) {
                return rs.next();
            }
        }
    }

    /* ================== CLOSE ================== */
    @Override
    public void close() {
        try { if (conn != null) conn.close(); } catch (Exception ignore) {}
        try { if (kn != null) kn.close(); }     catch (Exception ignore) {}
    }
}
