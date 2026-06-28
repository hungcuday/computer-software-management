<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Welcome Back</title>

    <!-- Fonts & Icons -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">

    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Poppins', sans-serif; }

        body {
            display: flex; justify-content: center; align-items: center;
            min-height: 100vh;
            background-image: url('https://images.unsplash.com/photo-1451187580459-43490279c0fa?q=80&w=2072&auto=format&fit=crop');
            background-size: cover; background-position: center;
        }

        .login-box {
            width: 450px;
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.2);
            backdrop-filter: blur(15px); -webkit-backdrop-filter: blur(15px);
            border-radius: 20px; padding: 40px; color: white;
            box-shadow: 0 8px 32px 0 rgba(0, 0, 0, 0.37);
        }

        .login-header { text-align: center; margin-bottom: 22px; }
        .login-header h1 { font-size: 28px; font-weight: 600; letter-spacing: 1px; }
        .login-header p { font-size: 14px; font-weight: 300; color: #d1d1d1; }

        .input-box { position: relative; width: 100%; height: 50px; margin: 18px 0; }
        .input-box input {
            width: 100%; height: 100%;
            background: rgba(255, 255, 255, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.3);
            border-radius: 10px; outline: none; font-size: 16px; color: white;
            padding: 0 20px 0 45px;
        }
        .input-box input::placeholder { color: #d1d1d1; }
        .input-box .icon {
            position: absolute; left: 15px; top: 50%; transform: translateY(-50%);
            font-size: 18px; color: #d1d1d1;
        }

        .forgot-password { text-align: right; margin-top: -6px; margin-bottom: 16px; }
        .forgot-password a { color: #d1d1d1; font-size: 13px; text-decoration: none; }
        .forgot-password a:hover { text-decoration: underline; }

        .login-btn {
            width: 100%; height: 50px;
            background: linear-gradient(90deg, #4f46e5, #a259ff);
            border: none; border-radius: 10px; color: white;
            font-size: 16px; font-weight: 500; cursor: pointer; transition: all 0.3s ease;
        }
        .login-btn:hover { box-shadow: 0 0 15px rgba(162, 89, 255, 0.7); }

        .social-login { text-align: center; margin-top: 22px; }
        .social-icons {
            display: flex; justify-content: center; gap: 15px; margin-top: 12px;
        }
        .social-icons a {
            display: inline-flex; justify-content: center; align-items: center;
            width: 40px; height: 40px; border-radius: 50%;
            color: white; text-decoration: none; font-size: 18px; transition: all 0.3s ease;
        }
        .social-icons a.facebook { background-color: #1877F2; }
        .social-icons a.google   { background-color: #DB4437; }
        .social-icons a.twitter  { background-color: #1DA1F2; }
        .social-icons a:hover { transform: translateY(-3px); box-shadow: 0 4px 10px rgba(0,0,0,0.3); }

        .register-link { text-align: center; margin-top: 18px; font-size: 14px; }
        .register-link a { color: #a259ff; text-decoration: none; font-weight: 500; }
        .register-link a:hover { text-decoration: underline; }

        /* Alerts */
        .alert {
            padding: 14px; margin-bottom: 16px;
            border: 1px solid transparent; border-radius: 10px;
            text-align: center; font-size: 14px;
        }
        .alert-success {
            color: #e6fffa; background-color: rgba(26, 179, 148, 0.30);
            border-color: rgba(26, 179, 148, 0.50);
        }
        .alert-danger {
            color: #f8d7da; background-color: rgba(220, 53, 69, 0.30);
            border-color: rgba(220, 53, 69, 0.50);
        }
        .alert-info {
            color: #e6f4ff; background-color: rgba(59, 130, 246, 0.30);
            border-color: rgba(59, 130, 246, 0.50);
        }
    </style>
</head>
<body>

<div class="login-box">
    <div class="login-header">
        <h1>WELCOME BACK</h1>
        <p>Sign in to continue</p>
    </div>

    <!-- 1) Flash message (ưu tiên) -->
    <c:if test="${not empty sessionScope.flash_success}">
        <div class="alert alert-success">${sessionScope.flash_success}</div>
        <c:remove var="flash_success" scope="session"/>
    </c:if>
    <c:if test="${not empty sessionScope.flash_error}">
        <div class="alert alert-danger">${sessionScope.flash_error}</div>
        <c:remove var="flash_error" scope="session"/>
    </c:if>

    <!-- 2) Backup: query params (nếu bạn vẫn dùng redirect ?registered=1 hoặc ?logout=1) -->
    <c:if test="${empty sessionScope.flash_success and param.registered == '1'}">
        <div class="alert alert-success">Đăng ký thành công. Mời bạn đăng nhập.</div>
    </c:if>
    <c:if test="${param.logout == '1'}">
        <div class="alert alert-info">Bạn đã đăng xuất.</div>
    </c:if>

    <!-- 3) Hiển thị lỗi nếu LoginServlet forward về với request attribute 'error' -->
    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <!-- FORM LOGIN -->
    <form method="post" action="${pageContext.request.contextPath}/login" autocomplete="off" accept-charset="UTF-8">
        <div class="input-box">
            <input name="username" placeholder="Username" required>
            <i class="fa-solid fa-user icon"></i>
        </div>
        <div class="input-box">
            <input type="password" name="password" placeholder="Password" required>
            <i class="fa-solid fa-lock icon"></i>
        </div>

        <div class="forgot-password">
    <a href="${pageContext.request.contextPath}/forgot-password">Forgot Password?</a>
</div>


        <button type="submit" class="login-btn">LOGIN</button>
    </form>

    <div class="social-login">
        <div class="social-icons">
            <a href="#" class="facebook"><i class="fab fa-facebook-f"></i></a>
            <a href="#" class="google"><i class="fab fa-google"></i></a>
            <a href="#" class="twitter"><i class="fab fa-twitter"></i></a>
        </div>
    </div>

    <div class="register-link">
        <p>Don't have an account? <a href="${pageContext.request.contextPath}/register">Sign up now</a></p>
    </div>
</div>

</body>
</html>
