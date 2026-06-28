<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Account</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Poppins', sans-serif;
        }

        body {
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            /* Add some padding for better view on smaller screens */
            padding: 20px 0;
            background-image: url('https://images.unsplash.com/photo-1451187580459-43490279c0fa?q=80&w=2072&auto=format&fit=crop');
            background-size: cover;
            background-position: center;
        }

        .register-box {
            width: 480px; /* Increased width for more fields */
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.2);
            backdrop-filter: blur(15px);
            -webkit-backdrop-filter: blur(15px);
            border-radius: 20px;
            padding: 40px;
            color: white;
            box-shadow: 0 8px 32px 0 rgba(0, 0, 0, 0.37);
        }

        .register-header {
            text-align: center;
            margin-bottom: 30px;
        }

        .register-header h1 {
            font-size: 28px;
            font-weight: 600;
            letter-spacing: 1px;
        }

        .register-header p {
            font-size: 14px;
            font-weight: 300;
            color: #d1d1d1;
        }

        .input-box {
            position: relative;
            width: 100%;
            height: 50px;
            margin: 20px 0;
        }

        .input-box input {
            width: 100%;
            height: 100%;
            background: rgba(255, 255, 255, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.3);
            border-radius: 10px;
            outline: none;
            font-size: 16px;
            color: white;
            padding: 0 20px 0 45px;
        }
        
        .input-box input::placeholder {
            color: #d1d1d1;
        }
        
        .input-box .icon {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            font-size: 18px;
            color: #d1d1d1;
        }

        .register-btn {
            width: 100%;
            height: 50px;
            background: linear-gradient(90deg, #16a34a, #4ade80);
            border: none;
            border-radius: 10px;
            color: white;
            font-size: 16px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-top: 10px;
        }
        
        .register-btn:hover {
             box-shadow: 0 0 15px rgba(74, 222, 128, 0.6);
        }

        .login-link {
            text-align: center;
            margin-top: 25px;
            font-size: 14px;
        }
        
        .login-link a {
            color: #a259ff;
            text-decoration: none;
            font-weight: 500;
        }
        
        .login-link a:hover {
            text-decoration: underline;
        }
        
        /* JSP alert message styling */
        .alert {
            padding: 15px;
            margin-bottom: 20px;
            border: 1px solid transparent;
            border-radius: 10px;
            text-align: center;
            font-size: 14px;
        }
        .alert-danger {
            color: #f8d7da;
            background-color: rgba(220, 53, 69, 0.3);
            border-color: rgba(220, 53, 69, 0.5);
        }

    </style>
</head>
<body>

<div class="register-box">
    <div class="register-header">
        <h1>CREATE ACCOUNT</h1>
        <p>Get started with your new account</p>
    </div>

    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

<form method="post" action="${pageContext.request.contextPath}/register">
    <div class="input-box">
        <input name="fullName" placeholder="Họ tên" required value="${oldFullName}">
        <i class="fa-solid fa-user icon"></i>
    </div>
    <div class="input-box">
        <input type="email" name="email" placeholder="Email" required value="${oldEmail}">
        <i class="fa-solid fa-envelope icon"></i>
    </div>
    <div class="input-box">
        <input name="username" placeholder="Username" required value="${oldUsername}">
        <i class="fa-solid fa-user-tag icon"></i>
    </div>
    <div class="input-box">
        <input type="password" name="password" placeholder="Mật khẩu" required>
        <i class="fa-solid fa-lock icon"></i>
    </div>
    <div class="input-box">
        <input type="password" name="confirm" placeholder="Xác nhận mật khẩu" required>
        <i class="fa-solid fa-lock icon"></i>
    </div>
    
    <button type="submit" class="register-btn">SIGN UP</button>
</form>

    
    <div class="login-link">
        <p>Already have an account? <a href="${pageContext.request.contextPath}/login">Sign in</a></p>
    </div>
</div>

</body>
</html>