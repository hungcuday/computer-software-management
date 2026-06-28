<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thêm Sản Phẩm Mới | Admin Panel</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <style>
        :root { --primary-bg:#111; --secondary-bg:#1a1a1a; --card-bg:#1f1f1f; --accent-red:#e70000; --text-light:#f8f9fa; }
        body{font-family:'Poppins',sans-serif;background:var(--secondary-bg);color:var(--text-light);min-height:100vh;}
        .sidebar{height:100vh;width:250px;position:fixed;top:0;left:0;background:var(--primary-bg);padding-top:20px;border-right:1px solid #333;box-shadow:5px 0 15px rgba(0,0,0,.5);}
        .sidebar .nav-link{color:#ccc;padding:15px;margin:0 10px;transition:.3s;border-radius:5px;}
        .sidebar .nav-link:hover{background:var(--accent-red);color:#fff;font-weight:600;}
        .sidebar .nav-link.active{background:var(--accent-red);color:#fff;font-weight:600;}
        .main-content{margin-left:250px;padding:40px;}
        .admin-form{background:var(--card-bg);padding:30px;border-radius:8px;}
        .form-control, .form-select{background:#333;border:1px solid #444;color:var(--text-light);}
        .form-control:focus, .form-select:focus{background:#444;border-color:var(--accent-red);box-shadow:0 0 0 .25rem rgba(231, 0, 0, 0.25);}
        .form-label{color:#ccc;}
        .btn-danger{background:var(--accent-red);border-color:var(--accent-red);}
        .btn-danger:hover{background:#c00;border-color:#c00;}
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
            <li class="nav-item"><a class="nav-link active" href="${pageContext.request.contextPath}/admin/products"><i class="bi bi-box-seam"></i> Quản lý Sản Phẩm</a></li>
            <li class="nav-item"><a class="nav-link" href="#"><i class="bi bi-receipt-cutoff"></i> Quản lý Đơn Hàng</a></li>
            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin/users"><i class="bi bi-person-lines-fill"></i> Quản lý Người Dùng</a></li>
            <li class="nav-item mt-5"><a class="nav-link" href="${pageContext.request.contextPath}/logout"><i class="bi bi-door-open-fill"></i> Đăng Xuất</a></li>
        </ul>
    </div>

    <div class="main-content">
        <h1 class="mb-5 border-bottom pb-3 text-light">
            <i class="bi bi-plus-circle me-3 text-warning-emphasis"></i>Thêm Sản Phẩm Mới
            <small class=".text-warning d-block fs-6 mt-1">Nhập thông tin chi tiết cho sản phẩm mới.</small>
        </h1>
        
        <c:if test="${not empty sessionScope.error}">
            <div class="alert alert-danger" role="alert">
                <i class="bi bi-exclamation-triangle me-2"></i>${sessionScope.error}
                <c:remove var="error" scope="session"/>
            </div>
        </c:if>

        <div class="admin-form">
            <form action="${pageContext.request.contextPath}/admin/products/add" method="POST" enctype="multipart/form-data">
                <div class="mb-3">
                    <label for="productName" class="form-label">Tên Sản Phẩm:</label>
                    <input type="text" class="form-control" id="productName" name="productName" required>
                </div>

                <div class="row">
                    <div class="col-md-6 mb-3">
                        <label for="price" class="form-label">Giá Bán:</label>
                        <input type="number" class="form-control" id="price" name="price" min="0" step="1000" required>
                    </div>
                    <div class="col-md-6 mb-3">
                        <label for="stockQuantity" class="form-label">Số Lượng Tồn Kho:</label>
                        <input type="number" class="form-control" id="stockQuantity" name="stockQuantity" min="0" required>
                    </div>
                </div>
                
                <div class="mb-3">
                    <label for="category" class="form-label">Danh Mục:</label>
                    <input type="text" class="form-control" id="category" name="category" required>
                    <%-- Hoặc dùng Select nếu có Category Model:
                    <select class="form-select" id="category" name="category">
                        <option value="Laptop">Laptop</option>
                        <option value="Điện Thoại">Điện Thoại</option>
                        </select>
                    --%>
                </div>

                <div class="mb-3">
                    <label for="imageFile" class="form-label">Ảnh Sản Phẩm:</label>
                    <input type="file" class="form-control" id="imageFile" name="imageFile" accept="image/*" required>
                </div>
                
                <div class="mb-4">
                    <label for="description" class="form-label">Mô Tả:</label>
                    <textarea class="form-control" id="description" name="description" rows="5"></textarea>
                </div>

                <button type="submit" class="btn btn-danger me-2"><i class="bi bi-save me-2"></i>Lưu Sản Phẩm</button>
                <a href="${pageContext.request.contextPath}/admin/products" class="btn btn-secondary"><i class="bi bi-arrow-left me-2"></i>Quay lại</a>
            </form>
        </div>

    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>