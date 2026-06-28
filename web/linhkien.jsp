<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<fmt:setLocale value="vi_VN" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>MyShop | Linh Kiện</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css"/>
    <link href="https://unpkg.com/aos@2.3.1/dist/aos.css" rel="stylesheet">

    <style>
        /* Biến CSS đồng bộ với trang chủ */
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
        
        /* --- Navbar (Đồng bộ) --- */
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

        .form-control { /* Cập nhật cho form-control chung */
            background-color: #333;
            border: 1px solid #555;
            color: var(--text-light);
            border-radius: 0.5rem;
        }
        .form-control::placeholder {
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

        /* Dropdown Menu Cho User */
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
        .navbar-nav .badge { /* Cart Badge */
            background-color: var(--accent-red) !important;
            font-size: 0.75em;
        }

        /* --- Hero Section (Linh Kiện) --- */
        .hero-component {
            background: linear-gradient(135deg, #1f0f0f 0%, #1a1a1a 40%, var(--primary-bg) 100%);
            position: relative;
            padding: 5rem 0;
            color: var(--text-light);
            text-align: left;
            border-bottom: 1px solid #333;
        }
        .hero-component h1 {
            font-size: 3.2rem;
            font-weight: 800;
            line-height: 1.1;
        }
        .chip-category {
            display: inline-flex;
            align-items: center;
            gap: .5rem;
            padding: .35rem .85rem;
            border: 1px solid #3a3a3a;
            border-radius: 999px;
            background: var(--secondary-bg);
            color: var(--text-light);
            font-size: .9rem;
            font-weight: 500;
        }
        .btn-hero-primary {
            background-color: var(--accent-red);
            border-color: var(--accent-red);
            color: white;
            font-weight: 600;
            transition: all 0.3s ease;
        }
        .btn-hero-primary:hover {
            background-color: var(--accent-red-hover);
            border-color: var(--accent-red-hover);
            transform: translateY(-2px);
        }
        .btn-hero-secondary {
            background-color: transparent;
            border: 2px solid var(--accent-red);
            color: var(--accent-red);
            font-weight: 600;
            transition: all 0.3s ease;
        }
        .btn-hero-secondary:hover {
            background-color: var(--accent-red);
            color: white;
        }
        
        /* Hình ảnh trong Hero (Đã sửa cho ảnh đơn) */
        .hero-component .card-img-preview {
            background:#151515;
            border:1px solid #222;
            border-radius:1rem;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.4);
            overflow: hidden; /* Đảm bảo ảnh không tràn ra ngoài */
        }
        .hero-component .card-img-preview img {
            border-radius: 0.75rem;
        }
        
        /* --- Sidebar & Filter --- */
        .sidebar {
            background: var(--secondary-bg);
            border: 1px solid #333;
            border-radius: 1rem;
            padding: 1.5rem;
            box-shadow: 0 5px 20px rgba(0, 0, 0, 0.3);
        }
        .divider-custom {
            height: 1px;
            background: #333;
            margin: 1rem 0;
        }

        .nav-pill-custom {
            background: var(--primary-bg);
            color: var(--text-light);
            border: 1px solid #333;
            padding: 0.5rem 1rem;
            border-radius: 0.75rem;
            display: block;
            margin-bottom: 0.5rem;
            transition: all 0.2s ease;
            font-weight: 500;
        }
        .nav-pill-custom.active, .nav-pill-custom:hover {
            background: var(--accent-red);
            border-color: var(--accent-red);
            color: #fff;
            transform: translateX(5px);
        }
        .chip-brand-custom {
            display: inline-flex;
            gap: .4rem;
            align-items: center;
            border: 1px solid #333;
            padding: .35rem .75rem;
            border-radius: 999px;
            background: var(--primary-bg);
            color: var(--text-light);
            font-size: .9rem;
            transition: all 0.2s ease;
        }
        .chip-brand-custom:hover {
             background: var(--accent-red);
             border-color: var(--accent-red);
             color: #fff;
        }
        
        /* --- Product Card (Đồng bộ) --- */
        .product-card {
            background: var(--secondary-bg);
            border: 1px solid #333;
            border-radius: 1rem;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3);
            transition: all 0.35s ease-in-out;
            overflow: hidden;
        }
        .product-card:hover {
            transform: translateY(-8px); /* Giảm độ nảy để phù hợp hơn với list view */
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.5);
            border-color: var(--accent-red);
        }
        .product-card .img-wrap {
            position:relative;
            border-bottom:1px solid #333;
            background-color: #000;
        }
        .product-card .thumb {
            aspect-ratio: 1 / 1;
            object-fit: contain;
            width:100%;
            display:block;
            height:200px;
            padding: 1rem;
            transition: transform 0.35s ease-in-out;
        }
        .product-card:hover .thumb {
             transform: scale(1.05);
        }
        .product-card .ribbon {
            position:absolute;
            left:12px;
            top:12px;
            padding:.25rem .5rem;
            background:rgba(231,0,0,0.9);
            color:#fff;
            font-weight:700;
            border-radius:8px;
            font-size:.75rem;
            z-index: 10;
        }
        .product-card .brand-chip-detail {
            position:absolute;
            right:12px;
            top:12px;
            padding:.25rem .55rem;
            border-radius:999px;
            background:rgba(255,255,255,.08);
            border:1px solid #444;
            font-size:.75rem;
            color: var(--text-light);
            z-index: 10;
        }

        .product-card .card-body {
            padding: 1.5rem;
            text-align: left;
        }
        .product-card .card-title {
            font-size: 1.15rem;
            font-weight: 700;
            color: var(--text-light);
            white-space: normal;
            overflow: hidden;
            text-overflow: ellipsis;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            min-height: 2.8em;
            margin-bottom: 0.5rem;
        }
        .product-card .card-price {
            font-size: 1.4rem;
            font-weight: 800;
            color: var(--accent-red);
            margin-bottom: 0.5rem;
        }
        .product-card .card-meta {
            color: var(--text-muted);
            font-size: 0.85rem;
            margin-bottom: 0.5rem;
        }
        
        .stock-ok { color: #84cc16; border-color: #4d7c0f; background: #1a2e05; }
        .stock-low { color: #f59e0b; border-color: #92400e; background: #451a03; }
        .stock-out { color: #ef4444; border-color: #991b1b; background: #450a0a; }

        .btn-buy-card {
            background-color: var(--accent-red);
            border-color: var(--accent-red);
            color: white;
            font-weight: 600;
            border-radius: 0.5rem;
            transition: all 0.3s ease;
        }
        .btn-buy-card:hover {
            background-color: var(--accent-red-hover);
            border-color: var(--accent-red-hover);
        }
        .btn-details-card {
            background-color: transparent;
            border: 2px solid var(--text-muted);
            color: var(--text-muted);
            font-weight: 600;
            border-radius: 0.5rem;
            transition: all 0.3s ease;
        }
        .btn-details-card:hover {
            background-color: var(--accent-red);
            border-color: var(--accent-red);
            color: white;
        }

        .form-select {
            background-color: #333;
            border: 1px solid #555;
            color: var(--text-light);
            border-radius: 0.5rem;
        }
        
        /* --- Footer (Đồng bộ) --- */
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

<nav class="navbar navbar-expand-lg sticky-top">
    <div class="container">
        <a class="navbar-brand" href="${pageContext.request.contextPath}/"><i class="fa-solid fa-microchip me-2"></i>MyShop</a> <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav" aria-controls="mainNav" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="mainNav">
            <ul class="navbar-nav me-auto mb-2 mb-lg-0">
                <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/">Máy tính</a></li>
                <li class="nav-item">
                    <a class="nav-link active" href="${pageContext.request.contextPath}/accessories">Linh kiện</a>
                </li>

                <li class="nav-item">
                    <a class="nav-link ${pageContext.request.requestURI.endsWith('/phu-kien') ? 'active' : ''}"
                       href="<c:url value='/phu-kien'/>">
                        Phụ kiện
                    </a>
                </li>

                
            </ul>
            <form class="d-flex me-3" action="${pageContext.request.contextPath}/search" method="get" role="search">
                <input class="form-control me-2" type="search" name="q" placeholder="Tìm kiếm sản phẩm..." aria-label="Search">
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
                            0
                            <span class="visually-hidden">sản phẩm trong giỏ</span>
                        </span>
                    </a>
                </li>
            </ul>
        </div>
    </div>
</nav>

<section class="hero-component py-5">
    <div class="container">
        <div class="row align-items-center g-4">
            <div class="col-lg-7" data-aos="fade-right">
                <span class="chip-category mb-3"><i class="fa-solid fa-microchip me-2"></i> Linh kiện PC</span>
                <h1 class="mb-3">Hiệu Năng Tối Ưu, <br/> Build Dàn Máy Chuẩn Chuyên Nghiệp.</h1>
                <p class="lead mb-4" style="color:#cccccc">GPU, SSD/HDD, PSU, Case… sẵn sàng cho Gaming & Workstation.</p>
                <div class="d-flex gap-3">
                    <a href="#list" class="btn btn-hero-primary btn-lg"><i class="bi bi-arrow-right-circle-fill me-2"></i>Khám phá ngay</a>
                    <a href="${pageContext.request.contextPath}/build" class="btn btn-hero-secondary btn-lg"><i class="bi bi-gear-wide-connected me-2"></i>Xây dựng PC</a>
                </div>
            </div>
            <div class="col-lg-5" data-aos="fade-left" data-aos-delay="200">
                <div class="p-3 p-lg-4 rounded-4 card-img-preview d-flex justify-content-center align-items-center" style="height: 350px;">
                    <img class="w-100 rounded-3" style="object-fit: cover; height: 100%;"
                         src="https://file.hstatic.net/1000333506/article/promotion-mb-mc-nov-2023-785x466px1__1__06787acc592f493981ffc145282fc8aa_grande.png" 
                         alt="Bộ Linh Kiện PC">
                </div>
                </div>
        </div>
    </div>
</section>

<main class="container py-5">
    <div class="row g-4">
        <aside class="col-lg-3">
            <div class="sidebar">
                <div class="d-flex align-items-center justify-content-between mb-2">
                    <h5 class="mb-0 fw-bold">Bộ lọc</h5>
                    <a href="${pageContext.request.contextPath}/linh-kien" class="small text-muted">Xóa lọc</a>
                </div>
                <div class="divider-custom"></div>

                <div class="mb-4">
                    <div class="fw-semibold mb-2">Nhóm linh kiện</div>
                    <div class="d-grid">
                        <a class="nav-pill-custom active" href="?type=all">Tất cả</a>
                        <a class="nav-pill-custom" href="?type=gpu">GPU / VGA</a>
                        <a class="nav-pill-custom" href="?type=storage">Storage (SSD/HDD)</a>
                        <a class="nav-pill-custom" href="?type=psu">PSU (Nguồn)</a>
                        <a class="nav-pill-custom" href="?type=case">Case (Vỏ máy)</a>
                    </div>
                </div>

                <div class="divider-custom"></div>

                <div class="mb-4">
                    <div class="fw-semibold mb-2">Thương hiệu</div>
                    <div class="d-flex flex-wrap gap-2">
                        <a class="chip-brand-custom" href="?brand=Samsung"><i class="bi bi-buildings"></i> Samsung</a>
                        <a class="chip-brand-custom" href="?brand=Corsair"><i class="bi bi-buildings"></i> Corsair</a>
                        <a class="chip-brand-custom" href="?brand=NZXT"><i class="bi bi-buildings"></i> NZXT</a>
                        <a class="chip-brand-custom" href="?brand=AMD"><i class="bi bi-buildings"></i> AMD</a>
                    </div>
                </div>

                <div class="divider-custom"></div>

                <div class="mb-2">
                    <div class="fw-semibold mb-2">Khoảng giá (VNĐ)</div>
                    <div class="d-flex align-items-center gap-2">
                        <input type="number" min="0" step="50000" class="form-control" id="minPrice" placeholder="Từ">
                        <span class="text-muted">—</span>
                        <input type="number" min="0" step="50000" class="form-control" id="maxPrice" placeholder="Đến">
                    </div>
                    <button class="btn btn-primary-custom w-100 mt-3" id="applyPrice"><i class="bi bi-sliders me-1"></i>Áp dụng</button>
                </div>
            </div>
        </aside>

        <div class="col-lg-9">
            <div class="d-flex flex-wrap gap-3 align-items-center justify-content-between mb-4">
                 <!-- TÌM KIẾM TRÊN NAVBAR: gọi servlet /search -->
<form class="d-flex me-3" action="${pageContext.request.contextPath}/search" method="get" role="search">
    <input class="form-control me-2" type="search" name="q"
           placeholder="Tìm kiếm sản phẩm..."
           value="${fn:escapeXml(param.q)}" aria-label="Search">
    <button class="btn btn-primary-custom" type="submit"><i class="bi bi-search"></i></button>
</form>

                <div class="d-flex gap-2 align-items-center">
                    <label class="text-muted me-2 fw-medium">Sắp xếp:</label>
                    <select class="form-select" style="min-width:200px" onchange="location.href='?sort='+this.value">
                        <option value="newest">Mới nhất</option>
                        <option value="price_asc">Giá tăng dần</option>
                        <option value="price_desc">Giá giảm dần</option>
                    </select>
                </div>
            </div>

            <div id="list" class="row row-cols-2 row-cols-md-3 row-cols-lg-4 g-4">
                <c:forEach var="p" items="${accessories}" varStatus="loop">
                    <div class="col" data-aos="fade-up" data-aos-delay="${loop.index * 100}">
                        <div class="card product-card h-100">
                            <a class="img-wrap" href="${pageContext.request.contextPath}/product-detail?id=${p.productId}">
                                <span class="ribbon">LINH KIỆN</span>
                                <span class="brand-chip-detail"><i class="bi bi-cpu me-1"></i>${empty p.brand ? 'Brand' : p.brand}</span>
                                <img class="thumb"
                                     src="${pageContext.request.contextPath}/anhthuchanh/${p.image}"
                                     alt="${p.productName}"
                                     onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/placeholders/peripheral-1.jpg';">
                            </a>

                            <div class="card-body">
                                <a class="card-title d-block" href="${pageContext.request.contextPath}/product-detail?id=${p.productId}">
                                    ${p.productName}
                                </a>

                                <div class="card-meta">
                                    <i class="bi bi-tags me-1"></i>${empty p.category ? 'Component' : p.category}
                                    <span class="mx-2">•</span>
                                    <i class="bi bi-building me-1"></i>${empty p.manufacturer ? '—' : p.manufacturer}
                                </div>

                                <div class="d-flex align-items-center justify-content-between mb-3">
                                    <p class="card-price"><fmt:formatNumber value="${p.price}" type="number" maxFractionDigits="0"/>₫</p>
                                    <c:choose>
                                        <c:when test="${p.stockQuantity > 10}"><span class="stock-ok badge text-bg-success-subtle border"><i class="bi bi-check2-circle me-1"></i>Còn hàng</span></c:when>
                                        <c:when test="${p.stockQuantity > 0}"><span class="stock-low badge text-bg-warning-subtle border"><i class="bi bi-exclamation-circle me-1"></i>Sắp hết</span></c:when>
                                        <c:otherwise><span class="stock-out badge text-bg-danger-subtle border"><i class="bi bi-x-circle me-1"></i>Hết hàng</span></c:otherwise>
                                    </c:choose>
                                </div>

                                <div class="d-flex gap-2">
                                    <form method="post" action="${pageContext.request.contextPath}/cart/add" class="flex-grow-1">
                                        <input type="hidden" name="id" value="${p.productId}">
                                        <button class="btn btn-buy-card w-100"><i class="bi bi-bag-plus-fill me-1"></i> Thêm giỏ</button>
                                    </form>
                                    <a class="btn btn-details-card"
                                       href="${pageContext.request.contextPath}/product-detail?id=${p.productId}" title="Xem chi tiết">
                                        <i class="bi bi-eye"></i>
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:forEach>

                <c:if test="${empty accessories}">
                    <div class="col-12">
                        <div class="alert alert-info text-center mt-3" style="background-color: var(--secondary-bg); border-color: #333;">
                            <h4 class="alert-heading text-danger fw-bold">Rất tiếc!</h4>
                            <p class="mb-0">Không có sản phẩm nào. Thử thay đổi bộ lọc hoặc tìm kiếm nhé!</p>
                        </div>
                    </div>
                </c:if>
            </div>
        </div>
    </div>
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

    // Áp dụng lọc khoảng giá → cập nhật query string
    document.getElementById('applyPrice')?.addEventListener('click', () => {
        const min = document.getElementById('minPrice').value || '';
        const max = document.getElementById('maxPrice').value || '';
        const params = new URLSearchParams(window.location.search);
        if(min) params.set('min', min); else params.delete('min');
        if(max) params.set('max', max); else params.delete('max');
        location.search = params.toString();
    });
</script>
</body>
</html>