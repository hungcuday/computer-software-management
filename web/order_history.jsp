<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<fmt:setLocale value="vi_VN"/>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Lịch Sử Đơn Hàng Của Tôi</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        /* ... (CSS giữ nguyên) ... */
        body { 
            background-color: #f0f2f5; 
            color: #212529; 
            font-family: 'Poppins', sans-serif; 
        }
        h1, h2 { font-weight: 600; }
        .order-box { 
            border: none; 
            border-left: 6px solid; 
            padding: 20px; 
            margin-bottom: 25px; 
            border-radius: 12px; 
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08); 
            background-color: #ffffff;
            transition: transform 0.2s;
        }
        .order-box:hover { transform: translateY(-3px); }
        .pending { border-left-color: #ff9800; background-color: #fffae6; } 
        .success { border-left-color: #00bcd4; background-color: #e6faff; } 
        .canceled { border-left-color: #f44336; background-color: #ffe6e6; } 
        .status { font-weight: 700; text-transform: uppercase; font-size: 0.9em; }
        .total-amount { font-size: 1.35rem; font-weight: 800; color: #d32f2f; } 
        .order-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .order-header h4 {
            margin-bottom: 0;
            font-size: 1.25rem;
        }
    </style>
</head>
<body class="bg-light">
    
<div class="container py-5">
    
    <h1 class="mb-4 text-primary"><i class="bi bi-clock-history me-3"></i> Lịch Sử Đơn Hàng Của Tôi</h1>
    <hr class="mb-5">
    
    <c:if test="${not empty errorMsg}">
        <div class="alert alert-danger">${errorMsg}</div>
    </c:if>

    <h2 class="text-secondary mb-4"><i class="bi bi-hourglass-split me-2"></i> Đơn Hàng Đang Chờ Xử Lý</h2>
    <c:choose>
        <c:when test="${not empty pendingOrders}">
            <c:forEach var="order" items="${pendingOrders}">
                <div class="order-box pending">
                    <div class="order-header">
                        <h4 class="text-dark">
                            Đơn hàng #${order.orderId}
                        </h4>
                        <span class="badge bg-warning text-dark status p-2">CHỜ XỬ LÝ</span>
                    </div>

                    <p class="mb-1 text-muted"><strong>Ngày đặt:</strong> <fmt:formatDate value="${order.orderDate}" pattern="dd/MM/yyyy HH:mm"/></p>
                    <p class="mb-4"><strong>Tổng tiền:</strong> 
                        <span class="total-amount"><fmt:formatNumber value="${order.total}" pattern="#,##0 VNĐ"/></span>
                    </p>
                    
                    <%-- SỬA LỖI: Thêm ContextPath vào URL và nút Hủy --%>
                    <a href="${pageContext.request.contextPath}/order-detail-user?orderId=${order.orderId}" class="btn btn-sm btn-primary me-2 fw-bold">
                        <i class="bi bi-info-circle"></i> Xem chi tiết
                    </a>
                    <a href="${pageContext.request.contextPath}/cancel-order?orderId=${order.orderId}" 
                        class="btn btn-sm btn-danger fw-bold"
                        onclick="return confirm('Bạn có chắc chắn muốn hủy đơn hàng #${order.orderId} không?');">
                        <i class="bi bi-x-circle"></i> Hủy đơn hàng
                    </a>
                </div>
            </c:forEach>
        </c:when>
        <c:otherwise>
            <div class="alert alert-info border-0 shadow-sm">Bạn không có đơn hàng nào đang chờ xử lý.</div>
        </c:otherwise>
    </c:choose>

    <hr class="my-5">

    <h2 class="text-secondary mb-4"><i class="bi bi-check-circle-fill me-2"></i> Đơn Hàng Đã Xử Lý và Hoàn Tất</h2>
    <c:choose>
        <c:when test="${not empty processedOrders}">
            <c:forEach var="order" items="${processedOrders}">
                
                <%-- Logic kiểm tra trạng thái: Canceled -> Red, Others (Processed, Delivered) -> Blue/Green --%>
                <c:set var="isCanceled" value="${order.status eq 'CANCELED' or order.status eq 'ĐÃ HỦY'}"/>
                <c:set var="statusClass" value="${isCanceled ? 'canceled' : 'success'}"/>
                <c:set var="headerColor" value="${isCanceled ? 'text-danger' : 'text-primary'}"/>
                <c:set var="badgeClass" value="${isCanceled ? 'bg-danger' : 'bg-primary'}"/>

                <div class="order-box ${statusClass}">
                    <div class="order-header">
                        <h4 class="${headerColor}">
                            Đơn hàng #${order.orderId}
                        </h4>
                        <span class="badge ${badgeClass} status p-2">${order.status}</span>
                    </div>

                    <p class="mb-1 text-muted"><strong>Ngày đặt:</strong> <fmt:formatDate value="${order.orderDate}" pattern="dd/MM/yyyy HH:mm"/></p>
                    <p class="mb-4"><strong>Tổng tiền:</strong> 
                        <span class="total-amount"><fmt:formatNumber value="${order.total}" pattern="#,##0 VNĐ"/></span>
                    </p>
                    
                    <%-- SỬA LỖI: Thêm nội dung cho nút Xem chi tiết --%>
                   <a href="${pageContext.request.contextPath}/order-detail-user?orderId=${order.orderId}" class="btn btn-sm btn-outline-primary me-2 fw-bold">
                       <i class="bi bi-info-circle"></i> Xem chi tiết
                   </a>
                   
                   <%-- Tùy chọn: Thêm nút Đánh giá cho đơn hàng đã hoàn thành --%>
                   <c:if test="${not isCanceled and (order.status eq 'DELIVERED' or order.status eq 'ĐÃ GIAO')}">
                       <a href="${pageContext.request.contextPath}/review-product?orderId=${order.orderId}" class="btn btn-sm btn-outline-success fw-bold">
                           <i class="bi bi-star"></i> Đánh giá
                       </a>
                   </c:if>

                </div>
            </c:forEach>
        </c:when>
        <c:otherwise>
            <div class="alert alert-info border-0 shadow-sm">Bạn chưa có đơn hàng nào đã hoàn tất hoặc đã hủy.</div>
        </c:otherwise>
    </c:choose>
            
    <div class="text-center mt-4">
        <a href="${pageContext.request.contextPath}/" 
           class="btn btn-secondary btn-lg px-4">
            <i class="bi bi-arrow-left-circle me-2"></i> Trở về trang chủ
        </a>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>