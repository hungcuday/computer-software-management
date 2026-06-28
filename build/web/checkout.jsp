<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%-- Giả định User Entity có tên là User và có các Getter (getFullName, getTel, getAddress) --%>
<c:set var="user" value="${sessionScope.currentUser}"/>
<c:set var="cart" value="${sessionScope.CART}"/>
<fmt:setLocale value="vi_VN"/>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Thanh toán - Xác nhận Đơn hàng</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        /* Light Mode: Nền trắng, chữ đen, điểm nhấn màu xanh */
        body { 
            background-color: #f8f9fa; /* Nền trắng xám nhẹ */
            color: #212529; /* Chữ đen đậm */
            font-family: 'Poppins', sans-serif; 
        }
        /* Card nền trắng, viền nhẹ */
        .card { 
            background-color: #ffffff; /* Nền trắng */
            border: 1px solid #dee2e6; /* Viền xám nhẹ */
            box-shadow: 0 0.5rem 1rem rgba(0, 0, 0, 0.05); /* Shadow tinh tế */
        }
        /* Bảng màu nhẹ nhàng */
        .table-custom { 
            --bs-table-bg: #f8f9fa; /* Nền bảng trắng xám */
            color: #212529; 
        }
        .table-custom th, .table-custom td {
            border-color: #e9ecef; /* Viền bảng rất nhẹ */
        }
        /* Màu chủ đạo (Primary color) cho tiêu đề và nút */
        .text-primary-custom { 
            color: #007bff !important; /* Xanh dương (Blue) */
            font-weight: 700;
        }
        /* Màu nổi bật cho Tổng cộng */
        .text-accent { 
            color: #dc3545 !important; /* Đỏ (Accent Red) */
            font-weight: 700;
        }
        /* Input/Textarea sáng chữ */
        .form-control, .form-select { 
            background-color: #ffffff; 
            border-color: #ced4da; /* Viền xám */
            color: #495057; /* Chữ xám đậm */
        }
        .form-control:focus {
            border-color: #80bdff;
            box-shadow: 0 0 0 0.25rem rgba(0, 123, 255, 0.25);
        }
        .form-check-label {
            color: #212529; 
        }
        /* Nút hoàn tất đặt hàng nổi bật */
        .btn-checkout-custom {
            background-color: #28a745; /* Xanh lá cây (Success Green) */
            border-color: #28a745;
            transition: background-color 0.3s ease;
        }
        .btn-checkout-custom:hover {
            background-color: #218838; 
            border-color: #1e7e34;
        }
    </style>
</head>
<body class="bg-light">

<div class="container py-5">
    <h1 class="mb-4 text-primary-custom"><i class="bi bi-credit-card-2-front-fill me-2"></i>Xác nhận và Thanh toán</h1>
    <a href="cart" class="btn btn-outline-secondary mb-4"><i class="bi bi-arrow-left"></i> Quay lại Giỏ hàng</a>

    <c:if test="${not empty sessionScope.checkoutMsg}">
        <div class="alert alert-warning">${sessionScope.checkoutMsg}</div>
        <c:remove var="checkoutMsg" scope="session"/>
    </c:if>

    <div class="row g-4">
        
        <div class="col-lg-7">
            <div class="card p-4">
                <h4 class="mb-4 text-primary-custom"><i class="bi bi-truck me-2"></i>1. Thông tin Giao hàng</h4>
                <form action="checkout" method="POST">
                    
                    <div class="mb-3">
                        <label for="name" class="form-label">Tên người nhận (*)</label>
                        <input type="text" class="form-control" id="name" name="name" 
                               value="${user.fullName}" required>
                    </div>
                    <div class="mb-3">
                        <label for="tel" class="form-label">Điện thoại (*)</label>
                        <input type="tel" class="form-control" id="tel" name="tel" 
                               value="${user.tel}" required>
                    </div>
                    <div class="mb-3">
                        <label for="address" class="form-label">Địa chỉ Giao hàng (*)</label>
                        <textarea class="form-control" id="address" name="address" rows="3" required>${user.address}</textarea>
                    </div>
                    
                    <h4 class="mt-5 mb-4 text-primary-custom"><i class="bi bi-wallet-fill me-2"></i>2. Phương thức Thanh toán</h4>
                    
                    <div class="mb-3">
                        <label class="form-label">Chọn phương thức (*)</label>
                        <div class="form-check">
                            <input class="form-check-input" type="radio" name="paymentMethod" id="cod" value="COD" checked>
                            <label class="form-check-label" for="cod">
                                Thanh toán khi nhận hàng (COD)
                            </label>
                        </div>
                        <div class="form-check">
                            <input class="form-check-input" type="radio" name="paymentMethod" id="bank" value="BankTransfer">
                            <label class="form-check-label" for="bank">
                                Chuyển khoản ngân hàng
                            </label>
                        </div>
                    </div>
                    
                    <button type="submit" class="btn btn-checkout-custom btn-lg w-100 mt-4 fw-bold">
                        <i class="bi bi-bag-check-fill me-2"></i>HOÀN TẤT ĐẶT HÀNG
                    </button>
                </form>
            </div>
        </div>
        
        <div class="col-lg-5">
            <div class="card p-4 sticky-top" style="top: 20px;">
                <h4 class="mb-4 text-primary-custom"><i class="bi bi-list-check me-2"></i>3. Tóm tắt Đơn hàng</h4>
                
                <table class="table table-custom table-striped table-sm">
                    <thead>
                        <tr>
                            <th>Sản phẩm</th>
                            <th class="text-end">SL</th>
                            <th class="text-end">Thành tiền</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty cart.itemList}">
                                <c:forEach var="item" items="${cart.itemList}">
                                    <tr>
                                        <td>${item.productName}</td>
                                        <td class="text-end">${item.quantity}</td>
                                        <td class="text-end fw-bold text-accent"><fmt:formatNumber value="${item.lineTotal}" pattern="#,##0 VNĐ"/></td>
                                    </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="3" class="text-center text-muted fst-italic">Giỏ hàng hiện đang trống.</td>
                                </tr>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
                
                <hr style="border-color: #dee2e6;">
                
                <div class="d-flex justify-content-between fs-5 fw-bold mt-2">
                    <span>Tổng cộng:</span>
                    <span class="text-accent"><fmt:formatNumber value="${cart.totalAmount}" pattern="#,##0 VNĐ"/></span>
                </div>
            </div>
        </div>
        
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>