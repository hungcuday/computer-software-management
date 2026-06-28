<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Quản Lý Đơn Hàng Admin</title>
    
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    
    <style>
        body { 
            background-color: #1a1a1a; 
            color: #f8f9fa; 
        }
        .container { 
            max-width: 95%; 
            margin-top: 30px; 
        }
        .table-dark {
            --bs-table-bg: #2c2c2c;
            --bs-table-color: #f8f9fa;
        }
        .table-dark tbody tr:hover {
            background-color: #343a40 !important;
        }
        .badge-status {
            font-size: 0.85em;
            padding: 0.4em 0.7em;
            border-radius: 0.4rem;
        }
        h1 {
            color: #dc3545; 
            margin-bottom: 25px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1><i class="bi bi-receipt-cutoff me-2"></i> Danh Sách Đơn Hàng</h1>
        
        <c:if test="${not empty errorMessage}">
            <div class="alert alert-danger" role="alert">
                ${errorMessage}
            </div>
        </c:if>

        <c:choose>
            <c:when test="${not empty orderList}">
                <div class="table-responsive shadow rounded-3">
                    <table class="table table-dark table-hover table-striped align-middle">
                        <thead class="table-danger">
                            <tr>
                                <th>Mã ĐH</th>
                                <th>Tên Khách Hàng</th>
                                <th>Tổng Tiền</th>
                                <th>Ngày Đặt</th>
                                <th>Trạng Thái</th>
                                <th>Thao Tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="order" items="${orderList}">
                                <tr>
                                    <td>**#${order.orderId}**</td>
                                    <td>${order.name}</td>
                                    <td>
                                        <span class="text-warning fw-bold">
                                            <fmt:formatNumber value="${order.total}" type="currency" currencySymbol="VNĐ"/>
                                        </span>
                                    </td>
                                    <td>
                                        <fmt:formatDate pattern="dd/MM/yyyy HH:mm" value="${order.orderDate}" />
                                    </td>
                                    <td>
                                        <span class="badge badge-status 
                                            <c:choose>
                                                <c:when test="${order.status == 'pending'}">bg-warning text-dark</c:when>
                                                <c:when test="${order.status == 'shipping'}">bg-primary</c:when>
                                                <c:when test="${order.status == 'delivered'}">bg-success</c:when>
                                                <c:when test="${order.status == 'cancelled'}">bg-danger</c:when>
                                                <c:otherwise>bg-secondary</c:otherwise>
                                            </c:choose>
                                        ">
                                            ${order.status == 'pending' ? 'Chờ xác nhận' : 
                                              order.status == 'shipping' ? 'Đang giao' :
                                              order.status == 'delivered' ? 'Đã giao' : 
                                              order.status == 'cancelled' ? 'Đã hủy' : 'Không rõ'}
                                        </span>
                                    </td>
                                    <td>
                                        <a href="order-detail?orderId=${order.orderId}" class="btn btn-sm btn-info text-white">
                                            Xem Chi tiết
                                        </a>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
                
                <%-- Bắt đầu PHẦN PHÂN TRANG (PAGINATION) --%>
                <c:if test="${totalPages > 1}">
                    <nav aria-label="Page navigation" class="mt-4">
                        <ul class="pagination justify-content-center">
                            
                            <%-- Nút Trang trước --%>
                            <li class="page-item <c:if test='${currentPage == 1}'>disabled</c:if>">
                                <%-- Giả sử Servlet mapping là OrderListAdmin --%>
                                <a class="page-link" href="OrderListAdmin?page=${currentPage - 1}" aria-label="Previous">
                                    <span aria-hidden="true">&laquo;</span>
                                </a>
                            </li>
                            
                            <%-- Lặp qua các số trang --%>
                            <c:forEach begin="1" end="${totalPages}" var="i">
                                <li class="page-item <c:if test='${currentPage == i}'>active</c:if>">
                                    <a class="page-link" href="OrderListAdmin?page=${i}">${i}</a>
                                </li>
                            </c:forEach>
                            
                            <%-- Nút Trang kế tiếp --%>
                            <li class="page-item <c:if test='${currentPage == totalPages}'>disabled</c:if>">
                                <a class="page-link" href="OrderListAdmin?page=${currentPage + 1}" aria-label="Next">
                                    <span aria-hidden="true">&raquo;</span>
                                </a>
                            </li>
                        </ul>
                    </nav>
                    
                    <div class="text-center mt-2 text-muted">
                        Trang <strong>${currentPage}</strong> / <strong>${totalPages}</strong>
                    </div>
                </c:if>
                <%-- Kết thúc PHẦN PHÂN TRANG (PAGINATION) --%>
                
            </c:when>
            <c:otherwise>
                <div class="alert alert-info mt-4" role="alert">
                    <i class="bi bi-info-circle"></i> Hiện tại không có đơn hàng nào.
                </div>
            </c:otherwise>
        </c:choose>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>