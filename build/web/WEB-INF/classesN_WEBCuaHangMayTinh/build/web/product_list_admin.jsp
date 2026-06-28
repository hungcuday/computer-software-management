<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Sản Phẩm | Admin Panel</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <style>
        :root { --primary-bg:#111; --secondary-bg:#1a1a1a; --card-bg:#1f1f1f; --accent-red:#e70000; --text-light:#f8f9fa; }
        body{font-family:'Poppins',sans-serif;background:var(--secondary-bg);color:var(--text-light);min-height:100vh;}
        .sidebar{height:100vh;width:250px;position:fixed;top:0;left:0;background:var(--primary-bg);padding-top:20px;border-right:1px solid #333;box-shadow:5px 0 15px rgba(0,0,0,.5);}
        .sidebar .nav-link{color:#ccc;padding:15px;margin:0 10px;transition:.3s;border-radius:5px;display:flex;align-items:center;gap:.6rem;}
        .sidebar .nav-link:hover,.sidebar .nav-link.active{background:var(--accent-red);color:#fff;font-weight:600;}
        .main-content{margin-left:250px;padding:40px;}
        .admin-table{background:var(--card-bg);color:var(--text-light);border-radius:8px;overflow:hidden;}
        .admin-table thead th{color:var(--accent-red);font-weight:700;border-bottom:2px solid var(--accent-red);background:#111;}
        .admin-table tbody tr:hover{background:#2b2b2b!important;}
        .product-img{width:50px;height:50px;object-fit:contain;background:#333;border-radius:4px;}
        .price-col{font-weight:600;color:#28a745;}
        .btn-action{font-size:.8rem;padding:.4rem .75rem;font-weight:500;}
        .btn-danger{background:var(--accent-red);border-color:var(--accent-red);}
        .sidebar h3 i { font-size:1.1rem; }
    </style>
</head>
<body>
    <fmt:setLocale value="vi_VN"/>

    <c:if test="${empty sessionScope.currentUser || sessionScope.currentUser.role != 1}">
        <c:redirect url='${pageContext.request.contextPath}/login'/>
    </c:if>

    <!-- set biến active dựa trên requestURI để gán class active cho menu -->
    <c:set var="activePage" value="${pageContext.request.requestURI}" />

    <div class="sidebar">
        <h3 class="text-center text-uppercase fw-bold mb-5" style="color: var(--accent-red);">
            <i class="bi bi-cpu me-2"></i>MyShop ADMIN
        </h3>

        <ul class="nav flex-column">
            <li class="nav-item">
                <a class="${fn:contains(activePage, '/admin') && !fn:contains(activePage,'/admin/products') && !fn:contains(activePage,'/admin/orders') && !fn:contains(activePage,'/admin/users') ? 'nav-link active' : 'nav-link'}"
                   href="${pageContext.request.contextPath}/admin">
                    <i class="bi bi-speedometer2 me-2"></i> Trang Chủ
                </a>
            </li>

            <li class="nav-item">
                <a class="${fn:contains(activePage, '/admin/products') ? 'nav-link active' : 'nav-link'}"
                   href="${pageContext.request.contextPath}/admin/products">
                    <i class="bi bi-box-seam me-2"></i> Quản lý Sản Phẩm
                </a>
            </li>

            <li class="nav-item">
                <a class="${fn:contains(activePage, '/admin/orders') ? 'nav-link active' : 'nav-link'}"
                   href="${pageContext.request.contextPath}/admin/orders">
                    <i class="bi bi-receipt-cutoff me-2"></i> Quản lý Đơn Hàng
                </a>
            </li>

            <li class="nav-item">
                <a class="${fn:contains(activePage, '/admin/users') ? 'nav-link active' : 'nav-link'}"
                   href="${pageContext.request.contextPath}/admin/users">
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

    <div class="main-content">
        <h1 class="mb-5 border-bottom pb-3 text-light">
            <i class="bi bi-box-seam me-3 text-danger"></i>Danh Sách Sản Phẩm
            <small class=".text-success-emphasis d-block fs-6 mt-1">Quản lý kho hàng và thông tin chi tiết sản phẩm.</small>
        </h1>

        <c:if test="${not empty sessionScope.error}">
            <div class="alert alert-danger" role="alert">
                <i class="bi bi-exclamation-triangle me-2"></i>${sessionScope.error}
                <c:remove var="error" scope="session"/>
            </div>
        </c:if>
        <c:if test="${not empty sessionScope.success}">
            <div class="alert alert-success" role="alert">
                <i class="bi bi-check-circle me-2"></i>${sessionScope.success}
                <c:remove var="success" scope="session"/>
            </div>
        </c:if>

        <div class="mb-4 d-flex flex-wrap gap-2 justify-content-between align-items-center">
            <p class=".text-success-emphasis mb-0">
                <c:choose>
                    <c:when test="${not empty param.q}">
                        Kết quả cho từ khóa:
                        <span class="fw-bold text-danger">"${fn:escapeXml(param.q)}"</span> —
                    </c:when>
                </c:choose>
                Tổng số sản phẩm:
                <span class="fw-bold text-danger">
                    <c:out value="${productList != null ? productList.size() : 0}"/>
                </span>
            </p>

            <div class="d-flex gap-2">
                <!-- Form tìm kiếm -->
                <form class="d-flex gap-2" method="get" action="${pageContext.request.contextPath}/admin/products" role="search">
                    <input class="form-control" style="min-width:260px"
                           type="search" name="q" placeholder="Tìm theo tên, danh mục, hãng…"
                           value="${fn:escapeXml(param.q)}" aria-label="Search">
                    <button class="btn btn-outline-light" type="submit">
                        <i class="bi bi-search me-1"></i> Tìm
                    </button>
                    <c:if test="${not empty param.q}">
                        <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/admin/products" title="Xóa lọc">
                            <i class="bi bi-x-lg"></i>
                        </a>
                    </c:if>
                </form>

                <!-- Nút thêm sản phẩm -->
                <a href="${pageContext.request.contextPath}/admin/products/add" class="btn btn-danger">
                    <i class="bi bi-plus-circle me-2"></i>Thêm Sản Phẩm Mới
                </a>
            </div>
        </div>

        <c:choose>
            <c:when test="${not empty productList}">
                <div class="table-responsive">
                    <table class="table table-borderless admin-table align-middle">
                        <thead>
                            <tr>
                                <th>ID</th><th>Ảnh</th><th>Tên Sản Phẩm</th><th>Danh Mục</th>
                                <th>Giá Bán</th><th>Tồn Kho</th><th>Hành Động</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="p" items="${productList}">
                                <tr>
                                    <td><c:out value="${p.productId}"/></td>
                                    <td>
                                        <img src="${pageContext.request.contextPath}/anhthuchanh/${fn:escapeXml(p.image)}"
                                             alt="${fn:escapeXml(p.productName)}" class="product-img">
                                    </td>
                                    <td><span class=".text-primary-emphasis fw-medium">${fn:escapeXml(p.productName)}</span></td>
                                    <td><span class="badge bg-secondary">${fn:escapeXml(p.category)}</span></td>
                                    <td class="price-col"><fmt:formatNumber value="${p.price}" type="number" pattern="#,##0"/> đ</td>
                                    <td><span class="fw-bold"><c:out value="${p.stockQuantity}"/></span></td>
                                    <td>
                                        <a href="${pageContext.request.contextPath}/admin/products/edit?id=${p.productId}" class="btn btn-warning btn-action me-2"><i class="bi bi-pencil"></i> Sửa</a>
                                        <a href="#" onclick="confirmDelete(${p.productId}, '${fn:escapeXml(p.productName)}')" class="btn btn-danger btn-action"><i class="bi bi-trash"></i> Xóa</a>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:when>
            <c:otherwise>
                <div class="alert alert-info mt-4"><i class="bi bi-info-circle me-2"></i>Hiện không có sản phẩm nào để quản lý.</div>
            </c:otherwise>
        </c:choose>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Hàm JavaScript để xác nhận trước khi xóa
        function confirmDelete(productId, productName) {
            if (confirm(`Bạn có chắc chắn muốn xóa sản phẩm: ${productName} (ID: ${productId}) không? Hành động này không thể hoàn tác.`)) {
                window.location.href = "${pageContext.request.contextPath}/admin/products/delete?id=" + productId;
            }
        }
    </script>
</body>
</html>
