S<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>MyShop | Trang chủ</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">

    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css"/>

    <link href="https://unpkg.com/aos@2.3.1/dist/aos.css" rel="stylesheet">

    <style>
        /* CSS styles... (Giữ nguyên) */
        :root {
            --primary-bg: #1a1a1a;
            --secondary-bg: #222222;
            --text-light: #f8f9fa;
            --text-muted: #aaaaaa;
            --accent-red: #e70000;
            --accent-red-hover: #c40000;
        }

        body {
            font-family: 'Poppins', sans-serif;
            background-color: var(--primary-bg);
            color: var(--text-light);
            line-height: 1.6;
        }

        h1, h2, h3, h4, h5, h6 {
            color: var(--text-light);
            font-weight: 700;
        }

        p {
            color: var(--text-muted);
        }

        .fw-medium { font-weight: 500 !important; }
        .fw-semibold { font-weight: 600 !important; }
        .fw-boldest { font-weight: 800 !important; }

        /* --- Navbar --- */
        .navbar {
            background: var(--primary-bg);
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.4);
            padding-top: 0.75rem;
            padding-bottom: 0.75rem;
            border-bottom: 1px solid #333;
        }
        .navbar-brand {
            color: var(--accent-red) !important;
            font-weight: 800;
            font-size: 1.8rem;
            letter-spacing: -0.05em;
        }
        .navbar .nav-link {
            color: var(--text-light) !important;
            font-weight: 500;
            transition: color 0.3s ease;
            position: relative;
            padding-bottom: 0.5rem;
        }
        .navbar .nav-link:hover, .navbar .nav-link.active {
            color: var(--accent-red) !important;
        }
        .navbar .nav-link.active::after,
        .navbar .nav-link:hover::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 50%;
            transform: translateX(-50%);
            width: 70%;
            height: 3px;
            background-color: var(--accent-red);
            border-radius: 2px;
        }

        .form-control.me-2 {
            background-color: #333;
            border: 1px solid #555;
            color: var(--text-light);
            border-radius: 0.5rem;
        }
        .form-control.me-2::placeholder {
            color: #888;
        }

        .btn-primary-custom {
            background: var(--accent-red);
            border: none;
            color: white;
            transition: all 0.3s ease;
            box-shadow: 0 4px 10px rgba(231, 0, 0, 0.3);
            font-weight: 600;
            border-radius: 0.5rem;
        }
        .btn-primary-custom:hover {
            background: var(--accent-red-hover);
            transform: translateY(-2px);
            box-shadow: 0 7px 18px rgba(231, 0, 0, 0.4);
        }

        /* Cart Badge */
        .navbar-nav .badge {
            background-color: var(--accent-red) !important;
            font-size: 0.75em;
        }

        /* --- Dropdown Menu Cho User (Đã thêm CSS tùy chỉnh) --- */
        .dropdown-menu-dark {
            background-color: var(--secondary-bg);
            border: 1px solid #444;
            border-radius: 0.5rem;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.4);
            margin-top: 0.5rem;
        }
        .dropdown-menu-dark .dropdown-item {
            color: var(--text-light);
            padding: 0.5rem 1rem;
            transition: background-color 0.2s ease;
        }
        .dropdown-menu-dark .dropdown-item:hover,
        .dropdown-menu-dark .dropdown-item:focus {
            background-color: var(--accent-red);
            color: white;
        }

        /* --- Hero Section --- */
        .hero-section {
            /* Dòng CSS đã được cập nhật với URL mới */
            background: url('https://phunugioi.com/wp-content/uploads/2021/10/Hinh-anh-dan-PC-khung.jpg') no-repeat center center;
            background-size: cover;
            position: relative;
            padding: 8rem 0;
            color: var(--text-light);
            text-align: left;
            border-bottom: 1px solid #333;
            box-shadow: inset 0 -10px 20px rgba(0, 0, 0, 0.5);
        }
        .hero-section::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            /* Đảm bảo gradient tối hơn để chữ nổi bật */
            background: linear-gradient(to right, rgba(0, 0, 0, 0.8) 30%, rgba(0, 0, 0, 0.4) 70%, transparent 100%);
            z-index: 1;
        }
        .hero-content {
            position: relative;
            z-index: 2;
            max-width: 600px;
        }
        .hero-section h1 {
            font-size: 3.8rem;
            font-weight: 800;
            margin-bottom: 1.5rem;
            line-height: 1.1;
            color: var(--text-light);
            text-shadow: 2px 2px 5px rgba(0,0,0,0.8); /* Tăng shadow để nổi bật */
        }
        .hero-section p {
            font-size: 1.2rem;
            margin-bottom: 2.5rem;
            color: #cccccc;
            line-height: 1.5;
        }
        .hero-buttons .btn {
            font-size: 1.1rem;
            padding: 0.8rem 2rem;
            border-radius: 0.5rem;
            font-weight: 600;
        }
        .btn-hero-primary {
            background-color: var(--accent-red);
            border-color: var(--accent-red);
            color: white;
        }
        .btn-hero-primary:hover {
            background-color: var(--accent-red-hover);
            border-color: var(--accent-red-hover);
        }
        .btn-hero-secondary {
            background-color: transparent;
            border: 2px solid var(--accent-red);
            color: var(--accent-red);
        }
        .btn-hero-secondary:hover {
            background-color: var(--accent-red);
            border-color: var(--accent-red);
            color: white;
        }

        /* --- Page Header --- */
        .page-header {
            padding: 4rem 0 3rem;
            text-align: center;
        }
        .page-header h1 {
            font-weight: 800;
            font-size: 2.8rem;
            color: var(--text-light);
        }
        .page-header p {
            color: var(--text-muted);
            font-size: 1.1rem;
            max-width: 700px;
            margin: 0.5rem auto 0;
        }

        /* --- Product Card --- */
        .product-card {
            background: var(--secondary-bg);
            border: 1px solid #333;
            border-radius: 1rem;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3);
            transition: all 0.35s ease-in-out;
            overflow: hidden;
        }
        .product-card:hover {
            transform: translateY(-12px);
            box-shadow: 0 20px 45px rgba(0, 0, 0, 0.5);
            border-color: var(--accent-red);
        }

        .product-card .card-img-container {
            overflow: hidden;
            border-radius: 1rem 1rem 0 0;
            background-color: #000;
        }

        .product-card .card-img-top {
            aspect-ratio: 1 / 1;
            object-fit: contain;
            transition: transform 0.35s ease-in-out;
            padding: 1rem;
        }

        .product-card:hover .card-img-top {
            transform: scale(1.05);
        }

        .product-card .card-body {
            padding: 1.5rem;
            position: relative;
            text-align: left;
            min-height: 150px;
        }

        .product-card .card-title {
            font-size: 1.2rem;
            font-weight: 700;
            color: var(--text-light);
            white-space: normal;
            overflow: hidden;
            text-overflow: ellipsis;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            min-height: 2.8em;
        }
        .product-card .card-price {
            font-size: 1.5rem;
            font-weight: 800;
            color: var(--accent-red);
            margin-top: 0.5rem;
            margin-bottom: 0.5rem;
        }
        .product-card .card-category {
            font-size: 0.85rem;
            color: var(--text-muted);
            margin-bottom: 0.5rem;
        }

    /* Khi ẩn thông tin, không chặn click vào nút */
.product-card:hover .card-text-info {
    opacity: 0;
    transform: translateY(-20px);
    position: absolute;
    width: calc(100% - 3rem);
    pointer-events: none; /* thêm dòng này để bỏ chặn click */
}

/* Đảm bảo nút có thể bấm được */
.product-card .card-buttons {
    position: relative;
    z-index: 5; /* đẩy nút lên trên */
}

/* Phòng trường hợp card khác vẫn đè */
.product-card .card-body {
    position: relative;
    z-index: 0;
}
        .product-card .card-text-info {
            transition: all 0.35s ease;
            z-index: 1;
        }

        .btn-buy, .btn-details {
            width: 100%;
            border-radius: 0.5rem;
            font-weight: 600;
            font-size: 1rem;
            padding: 0.6rem 1rem;
        }
        .btn-buy {
            background-color: var(--accent-red);
            border-color: var(--accent-red);
            color: white;
        }
        .btn-buy:hover {
            background-color: var(--accent-red-hover);
            border-color: var(--accent-red-hover);
        }
        .btn-details {
            background-color: transparent;
            border: 2px solid var(--text-muted);
            color: var(--text-muted);
        }
        .btn-details:hover {
            background-color: var(--accent-red);
            border-color: var(--accent-red);
            color: white;
        }

        /* --- Alerts (for no products) --- */
        .alert-info {
            background-color: var(--secondary-bg);
            border-color: #333;
            color: var(--text-light);
            border-radius: 1rem;
            padding: 2rem;
        }
        .alert-info .alert-heading {
            color: var(--accent-red);
            font-weight: 700;
        }
        .alert-info p {
            color: var(--text-muted);
        }

        /* --- Footer --- */
        .footer {
            background-color: var(--primary-bg);
            color: var(--text-muted);
            padding: 4rem 0;
            margin-top: 6rem;
            border-top: 1px solid #333;
        }
        .footer .navbar-brand {
            color: var(--accent-red) !important;
        }
        .footer a {
            color: var(--text-muted);
            text-decoration: none;
            transition: color 0.3s ease;
        }
        .footer a:hover {
            color: var(--accent-red);
        }
        .footer .social-icons a {
            font-size: 1.6rem;
            margin: 0 0.8rem;
            color: #555;
        }
        .footer .social-icons a:hover {
            color: var(--accent-red);
        }
    </style>
</head>
<body>
<fmt:setLocale value="vi_VN"/>

<nav class="navbar navbar-expand-lg sticky-top">
    <div class="container">
        <a class="navbar-brand" href="${pageContext.request.contextPath}/"><i class="fa-solid fa-microchip me-2"></i>MyShop</a> <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav" aria-controls="mainNav" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="mainNav">
            <ul class="navbar-nav me-auto mb-2 mb-lg-0">
                <li class="nav-item"><a class="nav-link active" href="${pageContext.request.contextPath}/">Máy tính</a></li>
                <li class="nav-item">
                    <a class="nav-link" href="${pageContext.request.contextPath}/accessories">Linh kiện</a>
                </li>

                <li class="nav-item">
                    <a class="nav-link ${pageContext.request.requestURI.endsWith('/phu-kien') ? 'active' : ''}"
                       href="<c:url value='/phu-kien'/>">
                        Phụ kiện
                    </a>
                </li>

 

            </ul>
           <form class="d-flex me-3" action="${pageContext.request.contextPath}/search" method="get" role="search">
    <input class="form-control me-2" type="search" name="q"
           placeholder="Tìm kiếm sản phẩm..."
           value="${fn:escapeXml(param.q)}" aria-label="Search">
    <button class="btn btn-primary-custom" type="submit"><i class="bi bi-search"></i></button>
</form>

            <ul class="navbar-nav">
                <c:choose>
                    <c:when test="${not empty sessionScope.currentUser}">
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle fw-semibold" href="#" id="userDropdown" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                                <i class="bi bi-person-circle me-1"></i>
                                ${sessionScope.currentUser.username}
                            </a>
                            <ul class="dropdown-menu dropdown-menu-dark dropdown-menu-end" aria-labelledby="userDropdown">
    <li>
        <a class="dropdown-item" href="${pageContext.request.contextPath}/customer/orderHistory">
            <i class="bi bi-clock-history me-2"></i>Lịch sử Đơn hàng
        </a>
    </li>
    <li><hr class="dropdown-divider"></li>
    <li><a class="dropdown-item" href="${pageContext.request.contextPath}/logout"><i class="bi bi-box-arrow-right me-2"></i>Đăng xuất</a></li>
</ul>
                        </li>
                    </c:when>
                    <c:otherwise>
                        <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/login">Đăng nhập</a></li>
                        <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/register">Đăng ký</a></li>
                    </c:otherwise>
                </c:choose>
                <li class="nav-item">
                    <a class="nav-link position-relative" href="${pageContext.request.contextPath}/cart">
                        <i class="bi bi-cart3 fs-5"></i>
                        <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill">
  ${sessionScope.CART != null ? sessionScope.CART.totalQuantity : 0}
  <span class="visually-hidden">sản phẩm trong giỏ</span>
</span>
                    </a>
                </li>
            </ul>
        </div>
        
    </div>
</nav>

<section class="hero-section">
    <div class="container">
        <div class="hero-content" data-aos="fade-right">
            <h1>Cấu Hình Mạnh Mẽ, <br> Trải Nghiệm Tuyệt Đỉnh.</h1>
            <p>Khám phá bộ sưu tập máy tính và linh kiện PC cao cấp nhất, tối ưu cho mọi nhu cầu từ Gaming đến làm việc chuyên nghiệp.</p>
            <div class="hero-buttons d-flex gap-3">
                <a href="#products-section" class="btn btn-hero-primary btn-lg"><i class="bi bi-arrow-right-circle-fill me-2"></i>Khám Phá Ngay</a>
                <a href="${pageContext.request.contextPath}/" class="btn btn-hero-secondary btn-lg"><i class="bi bi-gear-fill me-2"></i>Xây Dựng PC Của Bạn</a>
            </div>
        </div>
    </div>
</section>

<main class="container py-5">
    <div class="page-header" id="products-section">
    <c:choose>
        <c:when test="${not empty param.q}">
            <h1>Kết quả cho: “<span class="text-danger"><c:out value='${param.q}'/></span>”</h1>
            <p>Hiển thị các sản phẩm có tên chứa từ khóa bạn nhập.</p>
        </c:when>
        <c:otherwise>
            <h1>Sản Phẩm Nổi Bật</h1>
            <p>Chọn lựa từ những mẫu laptop, PC gaming, và linh kiện mới nhất, đảm bảo hiệu năng vượt trội và độ bền cao.</p>
        </c:otherwise>
    </c:choose>
</div>


    <c:choose>
        <c:when test="${not empty products}">
            <div class="row row-cols-1 row-cols-sm-2 row-cols-md-3 row-cols-lg-4 g-4">
                <c:forEach var="p" items="${products}" varStatus="loop">
                    <div class="col" data-aos="fade-up" data-aos-delay="${loop.index * 100}">
                        <div class="card product-card h-100">
                            <div class="card-img-container">
                                <img src="<c:url value='/anhthuchanh/${not empty p.image ? p.image : "no-image.png"}'/>"
                                     class="card-img-top" alt="<c:out value='${p.productName}'/>">
                            </div>
                            <div class="card-body">
                                <div class="card-text-info">
                                    <div class="card-category">${empty p.category ? 'Chưa phân loại' : p.category}</div>
                                    <h5 class="card-title"><c:out value="${p.productName}"/></h5>
                                    <p class="card-price">
                                        <fmt:formatNumber value="${p.price}" type="number" pattern="#,##0"/> đ
                                    </p>
                                </div>
                                <div class="card-buttons">
<form action="${pageContext.request.contextPath}/cart" method="post" class="d-grid">
  <input type="hidden" name="action" value="add">

  <input type="hidden" name="id" value="${not empty p.productId ? p.productId : p.product_id}">
  <input type="hidden" name="qty" value="1">
  <button class="btn btn-buy" type="submit">
    <i class="bi bi-bag-plus-fill me-2"></i>Thêm vào giỏ
  </button>
</form>

                                    <a href="${pageContext.request.contextPath}/product-detail?id=${p.productId}"
                                       class="btn btn-details">
                                        Xem chi tiết
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:when>
        <c:otherwise>
            <div class="col-12">
                <div class="alert alert-info text-center mt-5">
                    <h4 class="alert-heading">Rất tiếc!</h4>
                    <p>Hiện tại chưa có sản phẩm nào trong danh mục này. Vui lòng quay lại sau.</p>
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</main>

<footer class="footer">
    <div class="container text-center">
        <a class="navbar-brand" href="${pageContext.request.contextPath}/"><i class="fa-solid fa-microchip me-2"></i>MyShop</a>
        <p class="mt-3 mb-4">Chuyên cung cấp các sản phẩm công nghệ chất lượng hàng đầu.</p>
        <div class="social-icons mb-4">
            <a href="#" aria-label="Facebook"><i class="fab fa-facebook-f"></i></a>
            <a href="#" aria-label="Instagram"><i class="fab fa-instagram"></i></a>
            <a href="#" aria-label="Tiktok"><i class="fab fa-tiktok"></i></a>
            <a href="#" aria-label="Youtube"><i class="fab fa-youtube"></i></a>
        </div>
        <p class="mb-0 small">&copy; 2025 MyShop. All Rights Reserved.</p>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://unpkg.com/aos@2.3.1/dist/aos.js"></script>
<script>
    // Initialize AOS
    AOS.init({
        duration: 800,
        once: true,
        offset: 50, // trigger animation earlier
    });
</script>
</body>
</html>