<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%-- Đưa CART trong session vào request để EL đọc được --%>
<%
    Entity.Cart cart = (Entity.Cart) session.getAttribute("CART");
    if (cart == null) {
        cart = new Entity.Cart();
        session.setAttribute("CART", cart);
    }
    request.setAttribute("cart", cart);
%>

<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Giỏ hàng | MyShop</title>
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
  <style>
    :root{
      --primary-bg:#1a1a1a;
      --secondary-bg:#222;
      --text-light:#f8f9fa;
      --text-muted:#9aa0a6;
      --accent-red:#e70000;
      --accent-red-hover:#c40000;
      --card-radius:16px;
    }
    body{background:var(--primary-bg); color:var(--text-light); font-family: 'Poppins',system-ui,-apple-system,Segoe UI,Roboto; }
    a{ text-decoration:none }

    /* Wrapper */
    .cart-wrap{ padding:48px 0 }
    .page-title{
      font-weight:800; letter-spacing:-.02em; margin-bottom:16px;
    }
    .page-sub{ color:var(--text-muted) }

    /* Card */
    .card-dark{
      background:var(--secondary-bg);
      border:1px solid #333;
      border-radius: var(--card-radius);
      box-shadow: 0 14px 40px rgba(0,0,0,.35);
      overflow:hidden;
    }

    /* Table */
    .cart-table thead th{
      color:var(--text-muted);
      font-weight:600;
      border-color:#333!important;
    }
    .cart-table tbody td{
      vertical-align: middle;
      border-color:#333!important;
    }
    .thumb{
      width:72px; height:72px; object-fit:cover; border-radius:10px; background:#000;
    }

    /* Price & badges */
    .price{ font-weight:800; font-size:1.05rem; color:var(--text-light) }
    .money{ color:var(--accent-red); font-weight:800 }

    /* Buttons */
    .btn-outline-muted{
      border:1px solid #444; color:var(--text-muted);
    }
    .btn-outline-muted:hover{ border-color:var(--accent-red); color:#fff; background:var(--accent-red) }
    .btn-danger-soft{ background:rgba(231,0,0,.08); border:1px solid rgba(231,0,0,.25); color:#ffb3b3 }
    .btn-danger-soft:hover{ background:var(--accent-red); color:#fff }

    /* Empty state */
    .empty{
      text-align:center; padding:56px 20px;
    }
    .empty .ico{
      width:84px; height:84px; border-radius:22px;
      display:inline-flex; align-items:center; justify-content:center;
      background:rgba(231,0,0,.08); color:var(--accent-red);
      font-size:40px; margin-bottom:18px;
      border:1px solid rgba(231,0,0,.25);
    }
    .empty p{ color:var(--text-muted) }
  </style>
</head>
<body>

<div class="container cart-wrap">
  <div class="row justify-content-center">
    <div class="col-12 col-lg-10">
      <div class="d-flex align-items-end justify-content-between mb-3">
        <div>
          <h1 class="page-title">Giỏ hàng</h1>
          <p class="page-sub">Kiểm tra sản phẩm bạn đã thêm và tiến hành đặt hàng.</p>
        </div>
        <a class="btn btn-outline-muted" href="<c:url value='/'/>"><i class="bi bi-arrow-left me-2"></i>Tiếp tục mua sắm</a>
      </div>

      <div class="card-dark p-3 p-md-4">
        <c:if test="${not empty sessionScope.MSG}">
          <div class="alert alert-dark border-0" role="alert">
            ${sessionScope.MSG}
          </div>
          <c:remove var="MSG" scope="session"/>
        </c:if>

        <c:choose>
          <c:when test="${empty cart or empty cart.items}">
            <div class="empty">
              <div class="ico"><i class="bi bi-cart-x"></i></div>
              <h4 class="mb-2">Giỏ hàng đang trống</h4>
              <p>Hãy khám phá thêm các sản phẩm nổi bật của MyShop.</p>
              <a class="btn btn-outline-muted mt-2" href="<c:url value='/'/>">
                <i class="bi bi-compass me-2"></i>Khám phá ngay
              </a>
            </div>
          </c:when>
          <c:otherwise>
            <div class="table-responsive">
              <table class="table cart-table align-middle mb-0">
                <thead>
                  <tr>
                    <th style="width:80px"></th>
                    <th>Sản phẩm</th>
                    <th>Đơn giá</th>
                    <th style="width:140px">Số lượng</th>
                    <th class="text-end">Thành tiền</th>
                    <th style="width:80px"></th>
                  </tr>
                </thead>
                <tbody>
<c:forEach var="it" items="${cart.items.values()}">
						<tr>
							<td>
								<img class="thumb" src="<c:url value='/anhthuchanh/${empty it.image ? "no-image.png" : it.image}'/>" alt="${it.productName}">
							</td>
							<td class="fw-semibold">${it.productName}</td>
							<td class="price"><fmt:formatNumber value="${it.price}" type="number" pattern="#,##0"/> đ</td>
							
							<%-- ⭐ ĐOẠN ĐÃ SỬA: BỔ SUNG FORM CẬP NHẬT SỐ LƯỢNG ⭐ --%>
							<td>
								<form action="<c:url value='/cart'/>" method="post" class="d-flex align-items-center">
									<input type="hidden" name="action" value="update">
									<input type="hidden" name="id" value="${it.productId}">
									
									<%-- Nút GIẢM (-) --%>
									<button type="submit" name="qty" value="${it.quantity - 1}" class="btn btn-sm btn-outline-muted" 
											style="width: 32px; height: 32px; padding: 0;"
											${it.quantity <= 1 ? 'disabled' : ''}>
										<i class="bi bi-dash"></i>
									</button>
									
									<%-- Trường nhập số lượng --%>
									<input type="number" 
										name="qty" 
										value="${it.quantity}" 
										min="1" 
										class="form-control form-control-sm text-center mx-1" 
										style="width: 60px;"
										onchange="this.form.submit()" 
									/>
									
									<%-- Nút TĂNG (+) --%>
									<button type="submit" name="qty" value="${it.quantity + 1}" class="btn btn-sm btn-outline-muted" 
											style="width: 32px; height: 32px; padding: 0;">
										<i class="bi bi-plus"></i>
									</button>
								</form>
							</td>
							<%-- END ĐOẠN ĐÃ SỬA --%>
							
							<td class="text-end money"><fmt:formatNumber value="${it.lineTotal}" type="number" pattern="#,##0"/> đ</td>
							<td class="text-end">
								<form action="<c:url value='/cart'/>" method="post" class="d-inline">
									<input type="hidden" name="action" value="remove">
									<input type="hidden" name="id" value="${it.productId}">
									<button class="btn btn-sm btn-danger-soft"><i class="bi bi-trash"></i></button>
								</form>
							</td>
</tr>
	</c:forEach>
				</tbody>
              </table>
            </div>

            <hr class="border-secondary my-4">

            <div class="d-flex flex-column flex-md-row align-items-md-center justify-content-between gap-3">
              <div class="text-muted">Tổng số lượng: <strong class="text-light">${cart.totalQuantity}</strong></div>
              <div class="d-flex align-items-center gap-3">
                <div class="fs-5">Tổng cộng: <span class="money">
                  <fmt:formatNumber value="${cart.totalAmount}" type="number" pattern="#,##0"/> đ
                </span></div>
                <form action="<c:url value='/cart'/>" method="post">
                  <input type="hidden" name="action" value="clear">
                  <button class="btn btn-outline-muted" type="submit"><i class="bi bi-x-circle me-2"></i>Xóa toàn bộ</button>
                </form>
                <form action="<c:url value='/checkout'/>" method="post">
                  <button class="btn btn-danger" style="background:var(--accent-red); border:none" type="submit">
                    <i class="bi bi-bag-check-fill me-2"></i>Đặt hàng
                  </button>
                </form>
              </div>
            </div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>
  </div>
</div>

</body>
</html>
