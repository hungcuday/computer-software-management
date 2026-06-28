<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<fmt:setLocale value="vi_VN"/>

<%-- CẦN IMPORT CÁC CLASS NÀY CHO SCRIPTLET --%>
<%@ page import="entity.PromotionProduct" %>
<%@ page import="java.math.BigDecimal" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>MyShop | Khuyến Mãi Sốc</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css"/>
    <link href="https://unpkg.com/aos@2.3.1/dist/aos.css" rel="stylesheet">
    
    <style>
        /* KHỐI CSS GỐC CỦA BẠN (Cần đảm bảo toàn bộ khối CSS gốc được dán vào đây) */
        :root {
            --primary-bg: #1a1a1a;
            --secondary-bg: #222222;
            --text-light: #f8f9fa;
            --text-muted: #aaaaaa;
            --accent-red: #e74c3c;
            --sale-green: #27ae60;
            --card-bg: #282828;
        }

        body {
            font-family: 'Poppins', sans-serif;
            background-color: var(--primary-bg);
            color: var(--text-light);
            line-height: 1.6;
        }
        /* ... (Các style khác) ... */
        .product-card .card-img-container {
            position: relative;
            background-color: #000;
            padding: 1.5rem;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
    </style>
</head>
<body>
<fmt:setLocale value="vi_VN"/>

<c:set var="discountProducts" value="${requestScope.discountProducts}"/>

<nav class="navbar navbar-expand-lg sticky-top">
    <%-- KHÔI PHỤC CODE NAVBAR GỐC CỦA BẠN TẠI ĐÂY --%>
</nav>

<section class="flash-sale-section">
    <div class="container">
        <h2 class="fs-title mb-4">Khuyến mãi online</h2>
        
        <div class="d-flex align-items-center mb-4 p-3 rounded-3" style="background:#161616; border:1px solid #333;">
            <h5 class="mb-0 me-4 fw-semibold text-light">CHỈ CÒN:</h5>
            <div class="d-flex align-items-center me-5">
                <span class="fs-timer-unit" id="hour">00</span>
                <span>:</span>
                <span class="fs-timer-unit" id="minute">07</span>
                <span>:</span>
                <span class="fs-timer-unit" id="second">23</span>
            </div>
            
            <div class="fs-upcoming-events ms-auto d-none d-md-flex">
                <p class="mb-0">Sắp diễn ra: 15:00</p>
                <p class="mb-0">Sắp diễn ra: 18:00</p>
            </div>
        </div>

        <div class="row row-cols-1 row-cols-sm-2 row-cols-md-3 row-cols-lg-4 row-cols-xl-5 g-4">
            <c:forEach var="pp" items="${discountProducts}" varStatus="loop">
                
                <%-- SCRIPTLET ĐỂ XỬ LÝ PHÉP TOÁN BigDecimal --%>
                <%
                    PromotionProduct promoProduct = (PromotionProduct) pageContext.getAttribute("pp");
                    
                    BigDecimal originalPrice = promoProduct.getProduct().getPrice();
                    BigDecimal discountPrice = promoProduct.getDiscountPrice();

                    BigDecimal difference = originalPrice.subtract(discountPrice);
                    BigDecimal percent = BigDecimal.ZERO;
                    if (originalPrice.compareTo(BigDecimal.ZERO) > 0) {
                        percent = difference.divide(originalPrice, 2, java.math.RoundingMode.HALF_UP)
                                           .multiply(new BigDecimal(100));
                    }

                    pageContext.setAttribute("originalPriceValue", originalPrice);
                    pageContext.setAttribute("discountPercentValue", percent.intValue()); 
                %>
                <c:set var="discountPercent" value="${discountPercentValue}"/>

                <div class="col" data-aos="fade-up" data-aos-delay="${loop.index * 100}">
                    <div class="card product-card h-100">
                        <div class="card-img-container">
                            <%-- KHẮC PHỤC LỖI ẢNH: Dùng <c:url> để mã hóa khoảng trắng --%>
                            <img src="<c:url value='/anhthuchanh/${pp.product.image}'/>"
                                 class="card-img-top" 
                                 alt="<c:out value='${pp.product.productName}'/>" 
                                 onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/placeholders/peripheral-1.jpg';">
                        </div>
                        <div class="card-body">
                            <h6 class="card-title"><c:out value="${pp.product.productName}"/></h6>
                            
                            <div class="price-section">
                                <p class="new-price">
                                    <fmt:formatNumber value="${pp.discountPrice}" type="number" pattern="#,##0"/>₫
                                </p>
                                <p class="old-price">
                                    <fmt:formatNumber value="${originalPriceValue}" type="number" pattern="#,##0"/>₫
                                </p>
                                <span class="discount-percent">-<c:out value="${discountPercent}"/>%</span>
                            </div>

                            <div class="mt-auto">
                                <c:set var="soldCount" value="${pp.soldCount}"/>
                                <c:set var="stockCount" value="${pp.stockLimit}"/>
                                <c:set var="remainingStock" value="${stockCount - soldCount}"/>
                                <c:set var="progress" value="${(soldCount / stockCount) * 100}"/>

                                <div class="progress-bar-container">
                                    <div class="text-overlay">
                                        <c:if test="${remainingStock > 0}">
                                            Còn <c:out value="${remainingStock}"/> suất
                                        </c:if>
                                        <c:if test="${remainingStock <= 0}">
                                            Đã hết suất
                                        </c:if>
                                    </div>
                                    <div class="progress-bar" role="progressbar" style="width: ${progress}%;"></div>
                                </div>
                                
                                <a href="${pageContext.request.contextPath}/cart/add?productId=${pp.product.productId}&qty=1" class="btn btn-buy-card">Mua ngay</a>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
        
        <c:if test="${empty discountProducts}">
            <div class="alert alert-info text-center mt-5">
                <h4 class="alert-heading">Không có sản phẩm Flash Sale</h4>
                <p class="mb-0">Vui lòng quay lại sau để không bỏ lỡ những ưu đãi hấp dẫn nhất từ MyShop nhé!</p>
            </div>
        </c:if>
    </div>
</section>

<footer class="footer">
    <%-- KHÔI PHỤC CODE FOOTER CỦA BẠN TẠI ĐÂY --%>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://unpkg.com/aos@2.3.1/dist/aos.js"></script>
<script>
    AOS.init({ duration: 800, once: true, offset: 50 });
    
    function startTimer() {
        // Lấy giá trị Timer từ Servlet (hoặc fallback)
        let initialMinutes = ${requestScope.timerMinutes != null ? requestScope.timerMinutes : 7};
        let initialSeconds = ${requestScope.timerSeconds != null ? requestScope.timerSeconds : 23};
        
        let totalSeconds = initialMinutes * 60 + initialSeconds; 
        
        const hourEl = document.getElementById('hour');
        const minuteEl = document.getElementById('minute');
        const secondEl = document.getElementById('second');

        const interval = setInterval(() => {
            if (totalSeconds <= 0) {
                clearInterval(interval);
                hourEl.textContent = '00';
                minuteEl.textContent = '00';
                secondEl.textContent = '00';
                return;
            }

            const hours = Math.floor(totalSeconds / 3600);
            const minutes = Math.floor((totalSeconds % 3600) / 60);
            const seconds = totalSeconds % 60;

            hourEl.textContent = String(hours).padStart(2, '0');
            minuteEl.textContent = String(minutes).padStart(2, '0');
            secondEl.textContent = String(seconds).padStart(2, '0');
            
            totalSeconds--;
        }, 1000);
    }
    
    document.addEventListener('DOMContentLoaded', startTimer);
</script>
</body>
</html>