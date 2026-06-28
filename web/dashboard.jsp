<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard | Quản Lý MyShop</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
    
    <style>
        :root {
            --primary-bg: #1a1a1a;
            --secondary-bg: #222222;
            --accent-red: #e70000;
            --text-light: #f8f9fa;
        }
        body {
            font-family: 'Poppins', sans-serif;
            background-color: var(--secondary-bg);
            color: var(--text-light);
            min-height: 100vh;
        }
        .sidebar {
            height: 100vh;
            width: 250px;
            position: fixed;
            top: 0;
            left: 0;
            background-color: var(--primary-bg);
            padding-top: 20px;
            border-right: 1px solid #333;
            box-shadow: 2px 0 5px rgba(0,0,0,0.5);
        }
        .sidebar .nav-link {
            color: #ccc;
            padding: 15px;
            margin: 0 10px;
            transition: background-color 0.3s, color 0.3s;
            border-radius: 5px;
        }
        .sidebar .nav-link:hover, .sidebar .nav-link.active {
            background-color: var(--accent-red);
            color: white;
        }
        .main-content {
            margin-left: 250px;
            padding: 30px;
        }
        .card-admin {
            background-color: var(--primary-bg);
            border: 1px solid #333;
            color: var(--text-light);
            border-radius: 10px;
            transition: transform 0.3s;
        }
        .card-admin:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 20px rgba(0,0,0,0.5);
        }
        .card-admin .card-title {
            color: var(--accent-red);
            font-weight: 700;
        }
    </style>
</head>
<body>

    <!-- ✅ Kiểm tra đăng nhập và quyền -->
    <c:if test="${empty sessionScope.currentUser || sessionScope.currentUser.role != 1}">
        <c:redirect url="${pageContext.request.contextPath}/login"/>
    </c:if>

    <!-- ✅ Sidebar -->
    <div class="sidebar">
        <h3 class="text-center text-uppercase fw-bold mb-5" style="color: var(--accent-red);">
            <i class="bi bi-cpu me-2"></i>MyShop Admin
        </h3>
        <ul class="nav flex-column">
            <li class="nav-item">
                <a class="nav-link active" href="${pageContext.request.contextPath}/dashboard">
                    <i class="bi bi-speedometer2 me-2"></i> Trang Chủ
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" href="${pageContext.request.contextPath}/admin/products">
                    <i class="bi bi-box-seam me-2"></i> Quản lý Sản Phẩm
                </a>
            </li>
            <li class="nav-item">
                <!-- 🔴 ĐÃ CHỈNH CHI TIẾT LINK -->
                <a class="nav-link" href="${pageContext.request.contextPath}/admin/orders">
                    <i class="bi bi-receipt-cutoff me-2"></i> Quản lý Đơn Hàng
                </a>
            </li>
            <li class="nav-item">
                <a class="nav-link" href="${pageContext.request.contextPath}/admin/users">
                    <i class="bi bi-person-lines-fill me-2"></i> Quản lý Người Dùng
                </a>
            </li>
            <li class="nav-item mt-5">
                <a class="nav-link" href="${pageContext.request.contextPath}/logout">
                    <i class="bi bi-door-open-fill me-2"></i> Đăng Xuất
                </a>
            </li>
        </ul>
    </div>

    <!-- ✅ Nội dung chính -->
    <div class="main-content">
        <h1 class="mb-5 border-bottom pb-3">
            Chào mừng, <span style="color: var(--accent-red);">${sessionScope.currentUser.fullName}</span>!
        </h1>
        <p class="lead text-muted">Bảng điều khiển tổng quan hệ thống MyShop.</p>

        <div class="row g-4 mt-4">
            <div class="col-md-4">
                <div class="card card-admin p-4 text-center">
                    <div class="card-body">
                        <h5 class="card-title"><i class="bi bi-bag-plus me-2"></i>Tổng Sản Phẩm</h5>
                        <p class="fs-1 fw-bold">${totalProducts}</p>
                    </div>
                </div>
            </div>

            <div class="col-md-4">
                <div class="card card-admin p-4 text-center">
                    <div class="card-body">
                        <h5 class="card-title"><i class="bi bi-truck me-2"></i>Đơn Hàng Chờ Xử Lý</h5>
                        <p class="fs-1 fw-bold">${pendingOrders}</p>
                    </div>
                </div>
            </div>

            <div class="col-md-4">
                <div class="card card-admin p-4 text-center">
                    <div class="card-body">
                        <h5 class="card-title"><i class="bi bi-people me-2"></i>Người Dùng Mới</h5>
                        <p class="fs-1 fw-bold">${newUsers}</p>
                    </div>
                </div>
            </div>
        </div>

        <div class="mt-5 p-5 card-admin text-center">
            <h3>Khu vực biểu đồ và báo cáo chi tiết</h3>
            <p class="text-muted">Các chức năng thống kê nâng cao sẽ được phát triển thêm tại đây.</p>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
