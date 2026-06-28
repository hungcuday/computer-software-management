<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %> 
<%
    // NGĂN TRÌNH DUYỆT LƯU CACHE CỦA TRANG ADMIN
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate"); 
    response.setHeader("Pragma", "no-cache"); 
    response.setHeader("Expires", "0"); 
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Người Dùng | Admin Panel</title>
    
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    
    <style>
        /* --- CORE THEME DEFINITIONS --- */
        :root {
            --primary-bg: #111111;
            --secondary-bg: #1a1a1a;
            --card-bg: #1f1f1f;
            --accent-red: #e70000;
            --accent-red-shadow: rgba(231, 0, 0, 0.4);
            --text-light: #f8f9fa;
            --text-muted: #aaaaaa;
        }
        
        body {
            font-family: 'Poppins', sans-serif;
            background-color: var(--secondary-bg);
            color: var(--text-light);
            min-height: 100vh;
        }
        /* ... (Rest of CSS) ... */
        .sidebar {
            height: 100vh;
            width: 250px;
            position: fixed;
            top: 0;
            left: 0;
            background-color: var(--primary-bg);
            padding-top: 20px;
            border-right: 1px solid #333;
            box-shadow: 5px 0 15px rgba(0, 0, 0, 0.5);
        }
        .sidebar .nav-link {
            color: #ccc;
            padding: 15px;
            margin: 0 10px;
            transition: background-color 0.3s, color 0.3s;
            border-radius: 5px;
        }
        .sidebar .nav-link:hover, 
        .sidebar .nav-link.active {
            background-color: var(--accent-red);
            color: white;
            font-weight: 600;
        }
        .main-content {
            margin-left: 250px;
            padding: 40px; 
        }

        /* --- Table Style (High Contrast) --- */
        .admin-table {
            background-color: var(--card-bg);
            color: var(--text-light);
            border: 1px solid #333;
            border-radius: 8px;
            overflow: hidden; 
        }
        .admin-table thead th {
            color: var(--accent-red);
            font-weight: 700;
            border-bottom: 2px solid var(--accent-red);
            background-color: #111;
        }
        .admin-table tbody tr {
            transition: background-color 0.2s;
        }
        .admin-table tbody tr:hover {
            background-color: #2b2b2b !important; 
            box-shadow: 0 0 10px rgba(231, 0, 0, 0.1);
        }
        /* Style cho ID và Username nổi bật */
        .admin-table td:first-child { 
            color: #ffc107; 
            font-weight: 600;
        }
        .admin-table .username-col {
            font-weight: 600;
            color: #17a2b8 !important; 
        }
        
        /* --- Buttons --- */
        .btn-action {
            font-size: 0.8rem;
            padding: 0.4rem 0.75rem; 
            font-weight: 500;
            transition: transform 0.2s;
        }
        .btn-action:hover {
            transform: translateY(-1px);
        }
        .btn-warning {
            background-color: #ffc107;
            border-color: #ffc107;
            color: var(--primary-bg);
        }
        .btn-danger {
            background-color: var(--accent-red);
            border-color: var(--accent-red);
            color: white;
        }

        /* --- Alert Enhancement --- */
        .alert-custom {
            border-radius: 8px;
            margin-bottom: 25px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
        }
        .alert-success {
            background-color: #1e3b3e; 
            border-color: #1cb394;
            color: #1cb394;
        }
        .alert-danger {
            background-color: #3e1e1e; 
            border-color: #dc3545;
            color: #dc3545;
        }
    </style>
</head>
<body>

    <c:if test="${empty sessionScope.currentUser || sessionScope.currentUser.role != 1}">
    <c:redirect url='${pageContext.request.contextPath}/login'/>
</c:if>


    <%-- ĐỊNH NGHĨA BIẾN KIỂM TRA URI --%>
    <c:set var="currentURI" value="${pageContext.request.requestURI}"/>
    
    <div class="sidebar">
        <h3 class="text-center text-uppercase fw-bold mb-5" style="color: var(--accent-red);">
            <i class="bi bi-cpu me-2"></i>MyShop ADMIN
        </h3>
       <ul class="nav flex-column">
    <li class="nav-item">
        <a class="nav-link" href="${pageContext.request.contextPath}/admin">
            <i class="bi bi-speedometer2"></i> Trang Chủ
        </a>
    </li>

    <%-- QUẢN LÝ SẢN PHẨM --%>
    <li class="nav-item">
        <c:set var="isProductActive" value="${fn:contains(currentURI, '/admin/products')}"/>
        <a class="nav-link ${isProductActive ? 'active' : ''}"
           href="${pageContext.request.contextPath}/admin/products">
            <i class="bi bi-box-seam"></i> Quản lý Sản Phẩm
        </a>
    </li>

    <%-- QUẢN LÝ ĐƠN HÀNG --%>
    <li class="nav-item">
        <c:set var="isOrderActive" value="${fn:contains(currentURI, '/admin/orders')}"/>
        <a class="nav-link ${isOrderActive ? 'active' : ''}"
           href="${pageContext.request.contextPath}/admin/orders">
            <i class="bi bi-receipt-cutoff"></i> Quản lý Đơn Hàng
        </a>
    </li>

    <%-- QUẢN LÝ NGƯỜI DÙNG --%>
    <li class="nav-item">
        <c:set var="isUserActive" value="${fn:contains(currentURI, '/admin/users')}"/>
        <a class="nav-link ${isUserActive ? 'active' : ''}"
           href="${pageContext.request.contextPath}/admin/users">
            <i class="bi bi-person-lines-fill"></i> Quản lý Người Dùng
        </a>
    </li>

    <li class="nav-item mt-5">
        <a class="nav-link" href="${pageContext.request.contextPath}/logout">
            <i class="bi bi-door-open-fill"></i> Đăng Xuất
        </a>
    </li>
</ul>

    </div>

    <div class="main-content">
        <h1 class="mb-5 border-bottom pb-3 text-light">
            <i class="bi bi-person-lines-fill me-3 text-danger"></i>Danh Sách Tài Khoản Hệ Thống
            <small class=".text-warning-emphasis d-block fs-6 mt-1">Quản lý và điều chỉnh quyền hạn người dùng.</small>
        </h1>
        
        <%-- HIỂN THỊ THÔNG BÁO TỪ SESSION --%>
        <c:if test="${not empty sessionScope.message}">
            <div class="alert alert-success alert-dismissible fade show alert-custom" role="alert">
                <i class="bi bi-check-circle me-2"></i>${sessionScope.message}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <c:remove var="message" scope="session"/>
        </c:if>

        <c:if test="${not empty sessionScope.error}">
            <div class="alert alert-danger alert-dismissible fade show alert-custom" role="alert">
                <i class="bi bi-exclamation-triangle me-2"></i>${sessionScope.error}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <c:remove var="error" scope="session"/>
        </c:if>
        
        <%-- Hiển thị lỗi phát sinh từ doGet --%>
        <c:if test="${not empty error}">
            <div class="alert alert-danger" role="alert">Lỗi tải dữ liệu: ${error}</div>
        </c:if>
            <form class="mb-4 d-flex" action="${pageContext.request.contextPath}/admin/users" method="get">
    <input type="text" name="keyword" class="form-control me-2"
           placeholder="Tìm theo ID hoặc tên đăng nhập..."
           value="${param.keyword}">
    <button type="submit" class="btn btn-danger">
        <i class="bi bi-search"></i> Tìm kiếm
    </button>
</form>

    <%-- HIỂN THỊ THÔNG BÁO YÊU CẦU RESET MẬT KHẨU (JSTL, không scriptlet) --%>
<c:if test="${not empty fpNotis}">
  <div class="alert alert-warning alert-custom" role="alert" style="border-radius:10px;">
    <div class="d-flex align-items-center mb-2">
      <i class="bi bi-envelope-exclamation me-2"></i>
      <strong>Yêu cầu reset mật khẩu mới</strong>
      <span class="badge bg-danger ms-2">${fn:length(fpNotis)}</span>
    </div>

    <ul class="mb-3 ps-3">
      <c:forEach var="m" items="${fpNotis}">
        <!-- m có thể chứa <b>username</b> => dùng escapeXml=false để giữ định dạng -->
        <li><c:out value="${m}" escapeXml="false"/></li>
      </c:forEach>
    </ul>

    <form method="post" action="${pageContext.request.contextPath}/admin/clear-notify" class="mb-0">
      <button class="btn btn-sm btn-outline-light">Đánh dấu đã xem</button>
    </form>
  </div>
</c:if>

        <c:choose>
            
            <c:when test="${not empty userList}">
                <p class=".text-warning-emphasis">Tổng số tài khoản hiện có: <span class="fw-bold text-danger">${userList.size()}</span></p>
                <div class="table-responsive">
                    <table class="table table-borderless admin-table align-middle">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Username</th>
                                <th>Họ & Tên</th>
                                <th>Email</th>
                                <th>Vai Trò</th>
                                <th>Hành Động</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="user" items="${userList}">
                                <tr>
                                    <td>${user.userId}</td>
                                    <td><span class="username-col">${user.username}</span></td>
                                    <td>${user.fullName}</td>
                                    <td>${user.email}</td>
                                    <td>
                                        <c:choose>
                                            
                                            <c:when test="${user.role == 1}">
                                                <span class="badge bg-danger fw-bold"><i class="bi bi-shield-fill me-1"></i>ADMIN</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-secondary fw-medium">USER</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                <td>
  <!-- Sửa -->
  <a href="${pageContext.request.contextPath}/admin/users/edit?id=${user.userId}" 
     class="btn btn-warning btn-action me-2">
    <i class="bi bi-pencil"></i> Sửa
  </a>

  <!-- Reset MK: chỉ hiện nếu KHÔNG phải ADMIN -->
  <c:if test="${user.role != 1}">
    <form method="POST"
          action="${pageContext.request.contextPath}/admin/users"
          style="display:inline;"
          onsubmit="return confirm('Reset mật khẩu cho ${user.username}?');">
      <input type="hidden" name="action" value="reset">
      <input type="hidden" name="userId" value="${user.userId}">
      <button type="submit" class="btn btn-info btn-action me-2" style="color:#fff">
        <i class="bi bi-key"></i> Reset MK
      </button>
    </form>
  </c:if>

  <!-- Xóa (giữ nguyên) -->
  <form method="POST" action="${pageContext.request.contextPath}/admin/users"
        style="display:inline;"
        onsubmit="return confirm('Bạn có chắc chắn muốn xóa người dùng ${user.username}?');">
    <input type="hidden" name="action" value="delete">
    <input type="hidden" name="userId" value="${user.userId}">
    <button type="submit" class="btn btn-danger btn-action">
      <i class="bi bi-trash"></i> Xóa
    </button>
  </form>
</td>


                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:when>
            <c:otherwise>
                <div class="alert alert-info mt-4">
                    <i class="bi bi-info-circle me-2"></i>Hiện không có người dùng nào trong hệ thống.
                </div>
            </c:otherwise>
        </c:choose>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>