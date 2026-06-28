<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sửa Tài Khoản | Admin Panel</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        /* CSS gốc đã cung cấp - giữ nguyên để đảm bảo giao diện */
        :root { --primary-bg:#111; --secondary-bg:#1a1a1a; --card-bg:#1f1f1f; --accent-red:#e70000; --accent-red-shadow:rgba(231,0,0,.4); --text-light:#f8f9fa; --text-muted:#aaa; }
        body{font-family:'Poppins',sans-serif;background:var(--secondary-bg);color:var(--text-light);min-height:100vh}
        .sidebar{height:100vh;width:250px;position:fixed;top:0;left:0;background:var(--primary-bg);padding-top:20px;border-right:1px solid #333;box-shadow:5px 0 15px rgba(0,0,0,.5)}
        .main-content{margin-left:250px;padding:40px}
        .card-edit{background:var(--card-bg);border:1px solid #333;padding:3rem;border-radius:12px;box-shadow:0 10px 30px rgba(0,0,0,.5);transition:.3s}
        .card-edit:hover{border-color:var(--accent-red)}
        .form-control,.form-select{background:#2b2b2b;border:1px solid #444;color:var(--text-light);transition:.3s;height:50px}
        .form-control:focus,.form-select:focus{background:#2b2b2b;border-color:var(--accent-red);box-shadow:0 0 10px 1px var(--accent-red-shadow)}
        .form-label{color:var(--text-light);font-weight:600;margin-bottom:.5rem}
        .btn-action-primary{background:var(--accent-red);border:none;font-weight:600;padding:.75rem 2rem;transition:.3s;box-shadow:0 4px 10px var(--accent-red-shadow)}
        .btn-action-primary:hover{background:#c40000;transform:translateY(-2px);box-shadow:0 8px 20px var(--accent-red-shadow)}
        .btn-secondary-dark{background:#333;border-color:#555;color:var(--text-light)}
        .btn-secondary-dark:hover{background:#444;border-color:#666;color:var(--text-light)}
        .role-warning{background:rgba(255,193,7,.1);border-left:5px solid #ffc107;padding:1rem;border-radius:5px;color:#ffc107;font-size:.95rem}
    </style>
</head>
<body>
    <c:if test="${empty sessionScope.currentUser || sessionScope.currentUser.role != 1}">
        <c:redirect url='${pageContext.request.contextPath}/login'/>
    </c:if>

    <div class="sidebar">
        <h3 class="text-center text-uppercase fw-bold mb-5" style="color: var(--accent-red);">
            <i class="bi bi-cpu me-2"></i>MyShop ADMIN
        </h3>
        <ul class="nav flex-column">
            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin"><i class="bi bi-speedometer2"></i> Trang Chủ</a></li>
            <li class="nav-item"><a class="nav-link" href='${pageContext.request.contextPath}/admin/products'><i class="bi bi-box-seam"></i> Quản lý Sản Phẩm</a></li>
            <li class="nav-item"><a class="nav-link" href="#"><i class="bi bi-receipt-cutoff"></i> Quản lý Đơn Hàng</a></li>
            <li class="nav-item"><a class="nav-link active" href='${pageContext.request.contextPath}/admin/users'><i class="bi bi-person-lines-fill"></i> Quản lý Người Dùng</a></li>
            <li class="nav-item mt-5"><a class="nav-link" href='${pageContext.request.contextPath}/logout'><i class="bi bi-door-open-fill"></i> Đăng Xuất</a></li>
        </ul>
    </div>

    <div class="main-content">
        <h1 class="mb-5 border-bottom pb-3 text-light">
            <i class="bi bi-pencil-square me-3 text-danger"></i>Chỉnh Sửa Tài Khoản
            <small class="text-muted d-block fs-6 mt-1">ID: ${userToEdit.userId} | Username: ${userToEdit.username}</small>
        </h1>
        
        <c:if test="${not empty sessionScope.error}">
            <div class="alert alert-danger" role="alert">
                <i class="bi bi-x-octagon-fill me-2"></i>
                ${sessionScope.error}
            </div>
            <% session.removeAttribute("error"); %>
        </c:if>

        <div class="card-edit col-md-8 mx-auto">
            <c:if test='${empty userToEdit}'>
                <div class="alert alert-warning">
                    Không tìm thấy thông tin người dùng.
                    <a href='${pageContext.request.contextPath}/admin/users'>Quay lại danh sách</a>
                </div>
            </c:if>

            <c:if test='${not empty userToEdit}'>
                <form method="POST" action='${pageContext.request.contextPath}/admin/users/edit'>
                    <input type="hidden" name="userId" value='${userToEdit.userId}'/>

                    <div class="row g-4">
                        <div class="col-md-6">
                            <label for="username" class="form-label">Tên Đăng Nhập</label>
                            <input type="text" name="username" id="username" class="form-control" 
                                   value='${userToEdit.username}' required>
                        </div>
                        <div class="col-md-6">
                            <label for="fullName" class="form-label">Họ và Tên</label>
                            <input type="text" name="fullName" id="fullName" class="form-control" 
                                   value='${userToEdit.fullName}' required>
                        </div>
                    </div>

                    <div class="row g-4 mt-1">
                        <div class="col-md-6">
                            <label for="email" class="form-label">Email</label>
                            <input type="email" name="email" id="email" class="form-control" 
                                   value='${userToEdit.email}' required>
                        </div>
                        <div class="col-md-6">
                            <label for="role" class="form-label">Vai Trò (Role)</label>
                            <select name="role" id="role" class="form-select" required>
                                <option value="1" <c:if test="${userToEdit.role == 1}">selected</c:if>>1 - Quản trị viên (Admin)</option>
                                <option value="0" <c:if test="${userToEdit.role == 0}">selected</c:if>>0 - Người dùng thường (User)</option>
                            </select>
                        </div>
                    </div>

                    <c:if test='${userToEdit.role == 1}'>
                        <div class="role-warning mt-4">
                            <i class="bi bi-exclamation-triangle-fill me-2"></i>
                            Lưu ý: Đây là tài khoản Quản trị viên. Việc thay đổi vai trò có thể ảnh hưởng đến quyền truy cập hệ thống.
                        </div>
                    </c:if>

                    <hr class="my-5" style="border-top: 1px solid #333;">
                    <div class="d-flex justify-content-start gap-3">
                        <button type="submit" class="btn btn-action-primary"><i class="bi bi-save me-2"></i>Lưu Thay Đổi</button>
                        <a href='${pageContext.request.contextPath}/admin/users' class="btn btn-secondary-dark"><i class="bi bi-x-circle me-2"></i>Hủy và Quay Lại</a>
                    </div>
                    <p class="text-muted small mt-3">Mật khẩu chỉ có thể được thay đổi qua chức năng đặt lại mật khẩu hoặc trang hồ sơ cá nhân.</p>
                </form>
            </c:if>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>