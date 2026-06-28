<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %> 

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Chi tiết Đơn hàng #${order.orderId}</title>
    
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css" rel="stylesheet">
    
    <style>
        body { 
            background-color: #1a1a1a; 
            color: #f8f9fa; 
        }
        .container { 
            max-width: 1000px; 
            margin-top: 30px; 
            margin-bottom: 30px;
        }
        .card { 
            background-color: #212529; 
            border: 1px solid #343a40; 
            margin-bottom: 25px; 
        }
        h1, h2, h3 { 
            color: #dc3545; 
        }
        .order-meta strong {
            /* Sửa: Dùng màu sáng cho nhãn (label) */
            color: #f8f9fa; 
        }
        .order-meta p {
             /* Sửa: Đảm bảo giá trị cũng sáng lên */
             color: #dee2e6; 
             margin-bottom: 0.5rem;
        }
        .badge-status {
            font-size: 1em;
            padding: 0.5em 0.8em;
            border-radius: 0.5rem;
        }
        /* Tối ưu hóa bảng */
        .table-dark {
            --bs-table-bg: #2c2c2c;
            --bs-table-color: #f8f9fa;
        }
        .table-dark tbody tr:hover {
            background-color: #343a40 !important;
        }
        
        /* Tối ưu hóa khung ảnh */
        .product-img-container {
            width: 60px; 
            height: 60px; 
            overflow: hidden; 
            border-radius: 4px;
            display: flex;
            align-items: center;
            justify-content: center;
            background-color: #343a40; 
        }
        .product-img-container img {
            width: 100%; 
            height: 100%; 
            /* Dùng contain để ảnh (như chuột, bàn phím) không bị kéo giãn */
            object-fit: contain; 
        }
        .product-img-container i {
             font-size: 1.8rem;
             color: #6c757d;
        }
        .text-warning {
            color: #ffc107 !important;
        }
    </style>
</head>
<body>
    <fmt:setLocale value="vi_VN"/>

    <div class="container">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <a href="orders" class="btn btn-outline-danger">← Quay lại Danh sách</a>
            <h1>Chi tiết Đơn hàng <span class="text-white">#${order.orderId}</span></h1>
        </div>

        <c:if test="${param.msg == 'update_success'}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                **Cập nhật trạng thái thành công!**
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>
        <c:if test="${param.error == 'update_failed'}">
            <div class="alert alert-danger" role="alert">**Lỗi: Cập nhật trạng thái thất bại.**</div>
        </c:if>

        <div class="row">
            
            <div class="col-md-7">
                <div class="card p-4">
                    <h3 class="card-title text-white">Thông tin Đơn hàng</h3>
                    <div class="order-meta mt-3">
                        <p><strong>Ngày đặt:</strong> <fmt:formatDate pattern="dd/MM/yyyy HH:mm" value="${order.orderDate}" /></p>
                        <p><strong>Khách hàng:</strong> ${order.name}</p>
                        <p><strong>Điện thoại:</strong> ${order.tel}</p>
                        <p><strong>Địa chỉ:</strong> ${order.address}</p>
                        <p><strong>Phương thức TT:</strong> ${order.paymentMethod}</p>
                        <p><strong>Tổng tiền:</strong> <span class="fs-4 text-warning"><fmt:formatNumber value="${order.total}" pattern="#,##0 VNĐ"/></span></p>
                        <p><strong>Trạng thái hiện tại:</strong> 
                            <span class="badge badge-status 
                                <c:choose>
                                    <c:when test="${order.status == 'pending'}">bg-warning text-dark</c:when>
                                    <c:when test="${order.status == 'shipping'}">bg-primary</c:when>
                                    <c:when test="${order.status == 'delivered'}">bg-success</c:when>
                                    <c:when test="${order.status == 'cancelled'}">bg-danger</c:when>
                                    <c:otherwise>bg-secondary</c:otherwise>
                                </c:choose>
                            ">
                                ${order.status == 'pending' ? 'CHỜ XÁC NHẬN' : 
                                  order.status == 'shipping' ? 'ĐANG GIAO HÀNG' :
                                  order.status == 'delivered' ? 'ĐÃ GIAO THÀNH CÔNG' : 
                                  order.status == 'cancelled' ? 'ĐÃ HỦY' : 'Không rõ'}
                            </span>
                        </p>
                    </div>
                </div>
            </div>

            <div class="col-md-5">
                <div class="card p-4">
                    <h3 class="card-title text-white">Cập nhật Trạng thái</h3>
                    <form action="update-order-status" method="POST">
                        <input type="hidden" name="orderId" value="${order.orderId}">
                        
                        <div class="mb-3">
                            <label for="status" class="form-label">Trạng thái mới:</label>
                            <select id="status" name="status" class="form-select bg-dark text-white" required>
                                <option value="pending" ${order.status == 'pending' ? 'selected' : ''}>Chờ xác nhận</option>
                                <option value="shipping" ${order.status == 'shipping' ? 'selected' : ''}>Đang giao hàng</option>
                                <option value="delivered" ${order.status == 'delivered' ? 'selected' : ''}>Đã giao hàng</option>
                                <option value="cancelled" ${order.status == 'cancelled' ? 'selected' : ''}>Đã hủy</option>
                            </select>
                        </div>
                        
                        <button type="submit" class="btn btn-danger w-100">CẬP NHẬT</button>
                    </form>
                </div>
            </div>
        </div>

        <div class="card product-list p-4">
            <h3 class="card-title text-white">Sản phẩm đã đặt</h3>
            <div class="table-responsive">
                <table class="table table-dark table-striped mt-3">
                    <thead>
                        <tr>
                            <th>Ảnh</th>
                            <th>Tên sản phẩm</th>
                            <th>Giá</th>
                            <th>Số lượng</th>
                            <th>Thành tiền</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="detail" items="${details}">
                            <tr>
                                <td>
                                    <div class="product-img-container">
                                        <c:choose>
                                            <c:when test="${not empty detail.image}">
                                                <img src="<c:url value='/anhthuchanh/${fn:escapeXml(detail.image)}'/>" 
                                                     alt="${detail.productName}" 
                                                     onerror="this.onerror=null; this.src='<c:url value="/images/no-image.png"/>'">
                                            </c:when>
                                            <c:otherwise>
                                                <i class="bi bi-image-fill"></i>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </td>
                                <td>${detail.productName}</td>
                                <td><fmt:formatNumber value="${detail.price}" pattern="#,##0 VNĐ"/></td>
                                <td>${detail.quantity}</td>
                                <td><fmt:formatNumber value="${detail.subtotal}" pattern="#,##0 VNĐ"/></td>
                            </tr>
                        </c:forEach>
                    </tbody>
                    <tfoot>
                        <tr class="table-secondary text-dark total-row">
                            <td colspan="4" class="text-end fw-bold">TỔNG THANH TOÁN CUỐI CÙNG:</td>
                            <td class="fw-bold fs-5 text-danger"><fmt:formatNumber value="${order.total}" pattern="#,##0 VNĐ"/></td>
                        </tr>
                    </tfoot>
                </table>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>