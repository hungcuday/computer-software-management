<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Xác nhận Đơn hàng</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        body { background-color: #1a1a1a; color: #f8f9fa; font-family: 'Poppins', sans-serif; }
        .confirmation-box { background-color: #212529; border-radius: 1rem; padding: 40px; box-shadow: 0 10px 20px rgba(0,0,0,0.4); }
        .text-success-custom { color: #03dac6 !important; }
    </style>
</head>
<body class="bg-dark">

<div class="container py-5">
    <div class="row justify-content-center">
        <div class="col-md-8">
            <div class="confirmation-box text-center">
                <i class="bi bi-check-circle-fill text-success-custom display-1 mb-4"></i>
                
                <c:choose>
                    <c:when test="${not empty sessionScope.orderConfirmMsg}">
                        <h1 class="text-success-custom mb-3">Đặt hàng thành công!</h1>
                        <p class="lead mb-4">${sessionScope.orderConfirmMsg}</p>
                        <c:remove var="orderConfirmMsg" scope="session"/>
                    </c:when>
                    <c:otherwise>
                        <h1 class="text-warning mb-3">Xác nhận Đơn hàng</h1>
                        <p class="lead mb-4">Cảm ơn bạn đã mua hàng. Đơn hàng của bạn đang được xử lý.</p>
                    </c:otherwise>
                </c:choose>

                <p class="mb-4">Bạn sẽ nhận được email xác nhận chi tiết đơn hàng sớm nhất.</p>

                <a href="index.jsp" class="btn btn-danger btn-lg me-3">Tiếp tục mua sắm</a>
                <a href="order-history" class="btn btn-outline-light btn-lg">Xem Lịch sử Đơn hàng</a>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>