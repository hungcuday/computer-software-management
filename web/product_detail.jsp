<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page import="model.ReviewModel" %>
<%@ page import="Entity.Review" %>
<%@ page import="java.util.List" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${p.productName} - Chi tiết sản phẩm</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">

    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css"/>
    
    <style>
        /* --- DARK MODE VARIABLES (Đồng bộ với Trang chủ) --- */
        :root {
            --primary-bg: #1a1a1a; /* Nền tối sâu */
            --surface-dark: #222222; /* Nền khối/card */
            --text-light: #f8f9fa; /* Chữ sáng */
            --text-muted: #aaaaaa; /* Chữ phụ mờ */
            --accent-red: #e70000; /* Màu đỏ chủ đạo */
            --accent-red-hover: #c40000;
            --success-color: #03dac6; /* Xanh mint cho trạng thái thành công */
            --danger-color: #cf6679; /* Đỏ mờ cho hết hàng */
        }

        body {
            font-family: 'Poppins', sans-serif;
            background-color: var(--primary-bg);
            color: var(--text-light);
            line-height: 1.6;
        }
        
        /* Tiêu đề & Văn bản */
        h1, h2, h5 { color: var(--text-light); font-weight: 700; }
        .text-secondary { color: var(--text-muted) !important; }
        
        /* --- KHỐI CHÍNH SẢN PHẨM --- */
        .product-main-block {
            background-color: var(--surface-dark);
            border-radius: 1.5rem;
            padding: 2.5rem;
            box-shadow: 0 15px 40px rgba(0, 0, 0, 0.4);
            border: 1px solid #333;
        }

        /* ẢNH SẢN PHẨM */
        .product-cover {
            max-width: 100%;
            height: auto;
            border-radius: 1rem;
            object-fit: contain;
            aspect-ratio: 1 / 1;
            background-color: #000; /* Nền đen cho ảnh */
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.3);
            padding: 10px;
        }

        /* BADGES (THÔNG TIN) */
        .info-badge {
            font-size: 0.85rem;
            font-weight: 600;
            padding: 0.5em 0.8em;
            border-radius: 0.5rem;
            border: 1px solid transparent;
            margin-bottom: 0.5rem;
        }
        /* Phối màu cho Dark Mode: Nền tối, chữ sáng/màu nhấn */
        .badge-category { background-color: #333333 !important; color: var(--text-light) !important; border-color: #555; }
        .badge-brand { background-color: #004d40 !important; color: var(--success-color) !important; border-color: #018786; }
        .badge-manufacturer { background-color: #3b0000 !important; color: var(--accent-red) !important; border-color: #6a0000; }
        
        /* GIÁ */
        .product-price {
            font-size: 3rem; /* To hơn */
            font-weight: 800;
            color: var(--accent-red); /* Màu đỏ chủ đạo */
            letter-spacing: -0.05em;
        }

        /* TRẠNG THÁI TỒN KHO */
        .badge-stock {
            font-size: 1rem;
            font-weight: 700;
            padding: 0.6rem 1.2rem;
        }
        .text-bg-success { 
            background-color: var(--success-color) !important; 
            color: var(--primary-bg) !important;
        }
        .text-bg-danger { 
            background-color: var(--danger-color) !important; 
            color: var(--primary-bg) !important; 
        }

        /* --- ĐẶT MUA (CTA) --- */
        .btn-add-to-cart {
            background-color: var(--accent-red);
            border-color: var(--accent-red);
            color: white;
            font-weight: 700;
            font-size: 1.1rem;
            padding: 0.75rem 1.5rem;
            transition: all 0.3s ease;
            box-shadow: 0 4px 10px rgba(231, 0, 0, 0.3);
        }
        .btn-add-to-cart:hover {
            background-color: var(--accent-red-hover);
            border-color: var(--accent-red-hover);
            transform: translateY(-2px);
            box-shadow: 0 7px 18px rgba(231, 0, 0, 0.4);
        }
        
        .form-control-lg {
            background-color: #333;
            border-color: #555;
            color: var(--text-light);
        }

        /* --- SẢN PHẨM LIÊN QUAN --- */
        .related-card {
            background: #2b2b2b;
            border: 1px solid #333333;
            border-radius: 0.75rem;
            transition: all 0.35s ease-in-out;
            overflow: hidden;
            text-align: left;
        }

        .related-card:hover {
            transform: translateY(-6px);
            box-shadow: 0 15px 30px rgba(0, 0, 0, 0.5);
            border-color: var(--accent-red); /* Màu đỏ khi hover */
        }

        .related-card img {
            height: 180px;
            object-fit: contain;
            width: 100%;
            border-radius: 0.75rem 0.75rem 0 0;
            padding: 10px;
            background-color: #000;
        }

        .related-card .card-body {
            padding: 1rem;
        }
        .related-card .fw-semibold { color: var(--text-light); }
        .related-card .text-muted { color: var(--text-muted) !important; }
        .related-card .text-danger { color: var(--accent-red) !important; } /* Giá màu đỏ */
        
        /* --- FOOTER --- */
        .footer {
            background-color: var(--primary-bg);
            color: var(--text-muted);
            padding: 4rem 0;
            margin-top: 6rem;
            border-top: 1px solid #333;
        }
        .footer a { color: var(--text-muted); }
        .footer a:hover { color: var(--accent-red); }
        .footer .social-icons a { color: #555; }
        .footer .social-icons a:hover { color: var(--accent-red); }
        .footer .navbar-brand { color: var(--accent-red) !important; font-weight: 800; }
        /* --- ĐÁNH GIÁ SẢN PHẨM --- */
.rating-summary {
    display: flex;
    align-items: center;
    gap: 10px;
    margin-bottom: 0.5rem;
}

.rating-stars-display i {
    color: gold;
    margin-right: 2px;
}

.rating-count {
    color: var(--text-muted);
    font-size: 0.9rem;
}

.review-section {
    background-color: #222;
    border-radius: 1rem;
    padding: 1.5rem;
    margin-top: 2rem;
    border: 1px solid #333;
}

.review-box {
    border-bottom: 1px solid #333;
    padding: 0.75rem 0;
}

.review-box:last-child {
    border-bottom: none;
}

.review-author {
    font-weight: 600;
    color: var(--text-light);
}

.review-date {
    font-size: 0.8rem;
    color: var(--text-muted);
}

.review-comment {
    margin-top: 0.25rem;
    color: var(--text-light);
}

    </style>
</head>
<body class="bg-dark">
    <%
    // Lấy productId từ param "id" trên URL
    String pidStr = request.getParameter("id");
    int productId = 0;
    if (pidStr != null) {
        try {
            productId = Integer.parseInt(pidStr);
        } catch (NumberFormatException e) {
            productId = 0;
        }
    }

    ReviewModel rm = new ReviewModel();
    List<Review> reviewList = null;
    double avgRating = 0.0;

    if (productId > 0) {
        try {
            reviewList = rm.getReviewsByProductId(productId);
            avgRating = rm.getAverageRatingByProductId(productId);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    if (reviewList == null) {
        reviewList = new java.util.ArrayList<>();
    }
%>

<div class="container py-5">
    <c:if test="${not empty sessionScope.MSG}">
    <div class="alert alert-success alert-dismissible fade show" role="alert">
        ${sessionScope.MSG}
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
    <c:remove var="MSG" scope="session"/>
</c:if>

    <a href="${pageContext.request.contextPath}/" class="btn btn-outline-secondary mb-4 rounded-pill border-secondary text-light">
        <i class="bi bi-arrow-left me-1"></i> Về trang chủ
    </a>

    <div class="row g-5 product-main-block">
        <div class="col-lg-6 text-center">
            <img class="product-cover shadow-lg"
                 src="${pageContext.request.contextPath}/anhthuchanh/${empty p.image ? 'no-image.png' : p.image}"
                 alt="${p.productName}">
        </div>

        <div class="col-lg-6">
            <h1 class="h2 mb-3 fw-bold">${p.productName}</h1>

            <div class="mb-3 d-flex flex-wrap">
                <span class="badge info-badge badge-category me-2">${empty p.category ? 'Khác' : p.category}</span>
                <span class="badge info-badge badge-brand me-2"><i class="bi bi-tag-fill me-1"></i> ${empty p.brand ? '—' : p.brand}</span>
                <span class="badge info-badge badge-manufacturer"><i class="bi bi-factory me-1"></i> ${empty p.manufacturer ? '—' : p.manufacturer}</span>
            </div>

            <div class="product-price my-4">
                <fmt:formatNumber value="${p.price}" type="currency" currencyCode="VND"/>
            </div>
            <div class="rating-summary">
    <div class="rating-stars-display">
        <%
            // Hiển thị sao từ avgRating (làm tròn đến .0/.5)
            double rounded = Math.round(avgRating * 2.0) / 2.0; // làm tròn 0.5
            for (int i = 1; i <= 5; i++) {
                if (i <= (int) rounded) {
        %>
                    <i class="fa-solid fa-star"></i>
        <%
                } else if (i - rounded == 0.5) {
        %>
                    <i class="fa-regular fa-star-half-stroke"></i>
        <%
                } else {
        %>
                    <i class="fa-regular fa-star"></i>
        <%
                }
            }
        %>
    </div>
    <div>
        <span><%= String.format("%.1f", avgRating) %>/5</span>
        <span class="rating-count">(<%= reviewList.size() %> đánh giá)</span>
    </div>
</div>


            <div class="mb-4">
                <c:choose>
                    <c:when test="${p.stockQuantity > 0}">
                        <span class="badge text-bg-success badge-stock rounded-pill">
                            <i class="bi bi-check-circle-fill me-1"></i> **Còn hàng**: ${p.stockQuantity} sản phẩm
                        </span>
                    </c:when>
                    <c:otherwise>
                        <span class="badge text-bg-danger badge-stock rounded-pill">
                            <i class="bi bi-x-circle-fill me-1"></i> **Hết hàng**
                        </span>
                    </c:otherwise>
                </c:choose>
            </div>

            <hr class="my-4" style="border-color: #444;">

           <h2 class="h5 mt-4 mb-3 fw-semibold">Đặt mua ngay</h2>
<form method="post" action="${pageContext.request.contextPath}/cart">
    <!-- CartServlet sẽ đọc tham số action=add -->
    <input type="hidden" name="action" value="add">
    <input type="hidden" name="productId" value="${p.productId}">
    
    <div class="d-flex align-items-center gap-2 mb-3" style="max-width:340px">
        <div class="input-group">
            <button class="btn btn-outline-secondary" type="button" id="btnMinus" ${p.stockQuantity == 0 ? 'disabled' : ''}>
                <i class="bi bi-dash"></i>
            </button>
            <input type="number"
                   id="qtyInput"
                   name="qty"
                   class="form-control form-control-lg text-center"
                   value="1"
                   min="1"
                   max="${p.stockQuantity}"
                   ${p.stockQuantity == 0 ? 'disabled' : ''}>
            <button class="btn btn-outline-secondary" type="button" id="btnPlus" ${p.stockQuantity == 0 ? 'disabled' : ''}>
                <i class="bi bi-plus"></i>
            </button>
        </div>
        <span class="text-secondary small">Còn: ${p.stockQuantity}</span>
    </div>

    <div class="d-flex gap-2">
        <!-- 1) Thêm vào giỏ: submit bình thường -->
        <button name="flow" value="cart" class="btn btn-lg btn-add-to-cart" ${p.stockQuantity == 0 ? 'disabled' : ''}>
            <i class="bi bi-bag-plus-fill me-1"></i> Thêm vào giỏ
        </button>

        <!-- 2) Mua ngay: submit kèm flow=buyNow để chuyển tới checkout -->
        <button name="flow" value="buyNow" class="btn btn-lg btn-outline-light" ${p.stockQuantity == 0 ? 'disabled' : ''}>
            <i class="bi bi-lightning-charge-fill me-1"></i> Mua ngay
        </button>
    </div>
</form>


            <hr class="my-4" style="border-color: #444;">

            <h2 class="h5 mt-4 mb-3 fw-semibold">Mô tả sản phẩm</h2>
            <div class="text-secondary small" style="white-space: pre-wrap; line-height: 1.7;">
                ${empty p.description ? 'Chưa có mô tả chi tiết cho sản phẩm này.' : p.description}
            </div>
            <div class="review-section">
    <h2 class="h5 mb-3 fw-semibold">
        Đánh giá từ khách hàng
    </h2>

    <%
        if (reviewList.isEmpty()) {
    %>
        <p class="text-secondary small mb-0">
            Chưa có đánh giá nào cho sản phẩm này.
        </p>
    <%
        } else {
            for (Review r : reviewList) {
    %>
        <div class="review-box">
            <div class="d-flex justify-content-between align-items-center">
                <span class="review-author">
                    <i class="fa-solid fa-user me-1"></i>
                    <%= r.getUserName() == null ? "Khách hàng ẩn danh" : r.getUserName() %>
                </span>
                <span class="review-date">
                    <i class="fa-regular fa-clock me-1"></i>
                    <%= r.getReviewDate() %>
                </span>
            </div>
            <div class="rating-stars-display mt-1">
                <%
                    for (int i = 1; i <= 5; i++) {
                        if (i <= r.getRating()) {
                %>
                            <i class="fa-solid fa-star"></i>
                <%
                        } else {
                %>
                            <i class="fa-regular fa-star"></i>
                <%
                        }
                    }
                %>
            </div>
            <div class="review-comment">
                <%= (r.getComment() == null || r.getComment().trim().isEmpty()) 
                        ? "<i>Không có nhận xét.</i>" 
                        : r.getComment() %>
            </div>
        </div>
    <%
            }
        }
    %>
</div>


        </div>
    </div>

    <c:if test="${not empty related}">
        <hr class="my-5" style="border-color: #444;"/>
        <h2 class="h4 mb-4 fw-bold">Sản phẩm liên quan</h2>
        <div class="row g-4">
            <c:forEach var="r" items="${related}">
                <div class="col-6 col-md-4 col-lg-3">
                    <a class="text-decoration-none text-light" href="${pageContext.request.contextPath}/product-detail?id=${r.productId}">
                        <div class="card related-card h-100">
                            <img class="card-img-top"
                                 src="${pageContext.request.contextPath}/anhthuchanh/${empty r.image ? 'no-image.png' : r.image}"
                                 alt="${r.productName}">
                            <div class="card-body d-flex flex-column">
                                <div class="small text-muted mb-1">${empty r.brand ? '' : r.brand}</div>
                                <div class="fw-semibold mb-2 text-truncate" title="${r.productName}">${r.productName}</div>
                                <div class="text-danger fw-bolder mt-auto">
                                    <fmt:formatNumber value="${r.price}" type="currency" currencyCode="VND"/>
                                </div>
                            </div>
                        </div>
                    </a>
                </div>
            </c:forEach>
        </div>
    </c:if>
</div>

<footer class="footer">
    <div class="container text-center">
        <a class="navbar-brand fw-bold" href="#"><i class="fa-solid fa-microchip me-2"></i> MyShop</a>
        <p class="mt-3 mb-4 small">Chuyên cung cấp các sản phẩm công nghệ chất lượng hàng đầu.</p>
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
<script>
  (function () {
    var qty = document.getElementById('qtyInput');
    var btnMinus = document.getElementById('btnMinus');
    var btnPlus = document.getElementById('btnPlus');
    if (!qty) return;

    var min = parseInt(qty.min || '1', 10);
    var max = parseInt(qty.max || '999999', 10);

    function clamp() {
      var v = parseInt(qty.value || '1', 10);
      if (isNaN(v)) v = 1;
      v = Math.max(min, Math.min(max, v));
      qty.value = v;
    }

    btnMinus && btnMinus.addEventListener('click', function(){ qty.value = (parseInt(qty.value||'1',10) || 1) - 1; clamp(); });
    btnPlus && btnPlus.addEventListener('click',  function(){ qty.value = (parseInt(qty.value||'1',10) || 1) + 1; clamp(); });
    qty.addEventListener('input', clamp);
  })();
</script>

</body>
</html>