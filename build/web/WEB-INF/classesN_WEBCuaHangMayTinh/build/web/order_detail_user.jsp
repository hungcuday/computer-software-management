<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<fmt:setLocale value="vi_VN"/>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Chi tiết Đơn hàng #${order.orderId}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        /* Dark Mode Styling */
        body { background-color: #1a1a1a; color: #f8f9fa; font-family: 'Poppins', sans-serif; }
        .card-custom { background-color: #2c2c2c; border: 1px solid #444; box-shadow: 0 4px 8px rgba(0, 0, 0, 0.4); }
        .text-red { color: #ff5733 !important; } /* Đỏ cam nổi bật */
        .text-secondary-light { color: #adb5bd !important; }
        .product-img { width: 80px; height: 80px; object-fit: contain; background-color: #333; border-radius: 4px; }
        .item-row {
            border-bottom: 1px solid #333;
            padding-bottom: 20px;
            margin-bottom: 20px;
        }
        .item-info { flex-grow: 1; }

        /* LOGIC HIỂN THỊ TRẠNG THÁI */
        .badge { padding: 0.5em 0.8em; border-radius: 0.35rem; font-size: 0.9em; font-weight: bold; }
        .bg-status-pending { background-color: #ffc107 !important; color: #000 !important; }
        .bg-status-success { background-color: #198754 !important; color: #fff !important; }
        .bg-status-processing { background-color: #0d6efd !important; color: #fff !important; }
        .bg-status-canceled { background-color: #dc3545 !important; color: #fff !important; }

        /* Sao đánh giá */
        .rating-stars input { display: none; }
        .rating-stars label {
            cursor: pointer;
            color: #555;
        }
        .rating-stars input:checked ~ label {
            color: gold;
        }
    </style>
</head>
<body class="bg-dark">

<div class="container py-5">

    <c:if test="${not empty errorMsg}">
        <div class="alert alert-danger">${errorMsg}</div>
    </c:if>

    <div class="d-flex justify-content-between align-items-center mb-4">
        <a href="${pageContext.request.contextPath}/customer/orderHistory" class="btn btn-outline-secondary">
            <i class="bi bi-arrow-left me-1"></i> Quay lại Lịch sử đơn hàng
        </a>
        <h1 class="text-white">Chi tiết Đơn hàng <span class="text-red">#${order.orderId}</span></h1>
    </div>

    <div class="row g-4">

        <!-- Thông tin đơn hàng -->
        <div class="col-lg-5">
            <div class="card card-custom p-4 sticky-top" style="top: 20px;">
                <h4 class="mb-4 text-white"><i class="bi bi-info-circle-fill me-2"></i> Thông tin Đơn hàng</h4>

                <p class="mb-2"><strong>Trạng thái:</strong>
                    <span class="badge
                        <c:choose>
                            <c:when test="${order.status eq 'ĐÃ GIAO THÀNH CÔNG' or order.status eq 'DELIVERED'}">bg-status-success</c:when>
                            <c:when test="${order.status eq 'PENDING' or order.status eq 'CHỜ XỬ LÝ'}">bg-status-pending</c:when>
                            <c:when test="${order.status eq 'ĐANG XỬ LÝ' or order.status eq 'PROCESSING'}">bg-status-processing</c:when>
                            <c:when test="${order.status eq 'ĐÃ HỦY' or order.status eq 'CANCELED'}">bg-status-canceled</c:when>
                            <c:otherwise>bg-secondary</c:otherwise>
                        </c:choose>
                    ">
                        ${order.status}
                    </span>
                </p>
                <p class="mb-2 text-secondary-light"><strong>Ngày đặt:</strong> <fmt:formatDate value="${order.orderDate}" pattern="HH:mm dd/MM/yyyy"/></p>
                <p class="mb-2 text-secondary-light"><strong>Người nhận:</strong> ${order.name}</p>
                <p class="mb-2 text-secondary-light"><strong>Điện thoại:</strong> ${order.tel}</p>
                <p class="mb-2 text-secondary-light"><strong>Địa chỉ:</strong> ${order.address}</p>
                <p class="mb-2 text-secondary-light"><strong>Phương thức TT:</strong> ${order.paymentMethod}</p>

                <hr style="border-color: #555;">

                <div class="d-flex justify-content-between fs-5 fw-bold pt-2">
                    <span class="text-white">TỔNG THANH TOÁN:</span>
                    <span class="text-red"><fmt:formatNumber value="${order.total}" pattern="#,##0 VNĐ"/></span>
                </div>

                <!-- Nút HỦY ĐƠN HÀNG -->
                <c:if test="${order.status eq 'PENDING' or order.status eq 'CHỜ XỬ LÝ'}">
                    <div class="mt-4">
                        <a href="cancel-order?orderId=${order.orderId}"
                           class="btn btn-danger w-100 fw-bold"
                           onclick="return confirm('Bạn có chắc chắn muốn hủy đơn hàng #${order.orderId} không?');">
                            <i class="bi bi-x-circle-fill me-2"></i> HỦY ĐƠN HÀNG
                        </a>
                        <p class="small text-secondary-light mt-2 text-center">Đơn hàng chỉ có thể hủy khi đang chờ xử lý.</p>
                    </div>
                </c:if>

            </div>
        </div>

        <!-- Sản phẩm đã mua -->
        <div class="col-lg-7">
            <h4 class="mb-4 text-white"><i class="bi bi-cart-check-fill me-2"></i> Sản phẩm đã mua</h4>

            <c:if test="${empty details}">
                <div class="alert alert-info bg-secondary text-white border-0">Đơn hàng này không có sản phẩm nào.</div>
            </c:if>

            <c:forEach var="detail" items="${details}">
                <div class="card card-custom item-row p-3 d-flex flex-row align-items-center">
                    <img src="${pageContext.request.contextPath}/anhthuchanh/${detail.image}"
                         alt="${detail.productName}" class="product-img me-4">

                    <div class="item-info">
                        <h5 class="mb-1 text-light">${detail.productName}</h5>
                        <p class="mb-0 small text-secondary-light">
                            Đơn giá: <fmt:formatNumber value="${detail.price}" pattern="#,##0 VNĐ"/>
                        </p>
                        <p class="mb-1 fw-bold text-warning">
                            Số lượng: ${detail.quantity}
                        </p>
                        <p class="mb-0 fw-bold text-red">
                            Thành tiền: <fmt:formatNumber value="${detail.subtotal}" pattern="#,##0 VNĐ"/>
                        </p>

                        <!-- FORM ĐÁNH GIÁ: chỉ hiển thị khi đơn đã giao thành công -->
                        <c:if test="${order.status eq 'ĐÃ GIAO THÀNH CÔNG'
          or order.status eq 'DELIVERED'
          or order.status eq 'delivered'}">

                            <form action="ReviewServlet" method="post"
                                  class="mt-3 p-2 rounded" style="background:#333;">

                                <!-- truyền productId & orderId về servlet -->
                                <input type="hidden" name="product_id" value="${detail.productId}">
                                <input type="hidden" name="order_id" value="${order.orderId}">

                                <label class="text-warning mb-1 fw-bold">Đánh giá sản phẩm:</label>

                                <div class="d-flex gap-1 fs-5 text-warning rating-stars">
                                    <input type="radio" name="rating" value="5" id="s5-${detail.productId}" checked>
                                    <label for="s5-${detail.productId}">★</label>

                                    <input type="radio" name="rating" value="4" id="s4-${detail.productId}">
                                    <label for="s4-${detail.productId}">★</label>

                                    <input type="radio" name="rating" value="3" id="s3-${detail.productId}">
                                    <label for="s3-${detail.productId}">★</label>

                                    <input type="radio" name="rating" value="2" id="s2-${detail.productId}">
                                    <label for="s2-${detail.productId}">★</label>

                                    <input type="radio" name="rating" value="1" id="s1-${detail.productId}">
                                    <label for="s1-${detail.productId}">★</label>
                                </div>

                                <textarea name="comment"
                                          class="form-control form-control-sm mt-2"
                                          placeholder="Nhận xét của bạn..."
                                          style="background:#222; color:white;"></textarea>

                                <button type="submit"
                                        class="btn btn-sm btn-warning mt-2 fw-bold">
                                    Gửi đánh giá
                                </button>
                            </form>
                        </c:if>
                    </div>
                </div>
            </c:forEach>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
