<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Quên mật khẩu</title>
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">

  <style>
    body {
      background: linear-gradient(135deg, #ff6b6b, #d00000);
      min-height: 100vh;
      display: flex;
      justify-content: center;
      align-items: center;
      font-family: 'Poppins', sans-serif;
    }
    .card {
      border: none;
      border-radius: 20px;
      box-shadow: 0 8px 25px rgba(0, 0, 0, 0.2);
      background: #fff;
      padding: 30px;
      width: 100%;
      max-width: 450px;
      animation: fadeIn 0.7s ease;
    }
    .card h3 {
      font-weight: 600;
      color: #d00000;
      text-align: center;
      margin-bottom: 25px;
    }
    .btn-danger {
      background: #d00000;
      border: none;
      transition: 0.3s;
    }
    .btn-danger:hover {
      background: #9a0000;
    }
    .alert {
      border-radius: 10px;
    }
    @keyframes fadeIn {
      from { opacity: 0; transform: translateY(-20px); }
      to { opacity: 1; transform: translateY(0); }
    }
    .back-link {
      text-align: center;
      display: block;
      margin-top: 15px;
      color: #555;
      text-decoration: none;
      transition: color 0.3s;
    }
    .back-link:hover {
      color: #d00000;
      text-decoration: underline;
    }
  </style>
</head>

<body>
  <div class="card">
    <h3><i class="bi bi-shield-lock-fill me-2"></i>Quên mật khẩu</h3>

    <!-- Hiển thị thông báo -->
    <c:if test="${not empty sessionScope.msg}">
      <div class="alert alert-success"><i class="bi bi-check-circle-fill"></i> ${sessionScope.msg}</div>
      <c:remove var="msg" scope="session"/>
    </c:if>

    <c:if test="${not empty sessionScope.err}">
      <div class="alert alert-danger"><i class="bi bi-exclamation-triangle-fill"></i> ${sessionScope.err}</div>
      <c:remove var="err" scope="session"/>
    </c:if>

    <!-- Form nhập -->
    <form method="post" action="${pageContext.request.contextPath}/forgot-password">
      <div class="mb-3">
        <label class="form-label fw-medium">Tên đăng nhập</label>
        <input type="text" name="username" class="form-control form-control-lg" placeholder="Nhập tên đăng nhập..." required value="${param.username}">
      </div>
      <div class="mb-3">
        <label class="form-label fw-medium">Email của bạn</label>
        <input type="email" name="email" class="form-control form-control-lg" placeholder="Nhập email..." required value="${param.email}">
      </div>
      <button class="btn btn-danger w-100 py-2 fw-semibold">Gửi yêu cầu</button>
    </form>

    <a href="${pageContext.request.contextPath}/login" class="back-link">
      <i class="bi bi-arrow-left-circle"></i> Quay lại đăng nhập
    </a>
  </div>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
