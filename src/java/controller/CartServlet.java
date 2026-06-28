package controller;

import Entity.Cart;
import Entity.CartItem;
import Entity.Product;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.ProductsModel;

import java.io.IOException;

@WebServlet("/cart/*")
public class CartServlet extends HttpServlet {

    private ProductsModel productsModel;

    @Override
    public void init() throws ServletException {
        try {
            productsModel = new ProductsModel();
        } catch (Exception e) {
            throw new ServletException("Init ProductsModel failed", e);
        }
    }

    /* ----------------- Helpers ----------------- */

    private Cart getCart(HttpSession session) {
        Cart cart = (Cart) session.getAttribute("CART");
        if (cart == null) {
            cart = new Cart();
            session.setAttribute("CART", cart);
        }
        return cart;
    }

    private int parseInt(String s, int def) {
        try {
            return Integer.parseInt(s);
        } catch (Exception ignore) {
            return def;
        }
    }

    /**
     * Thêm 1 sản phẩm vào giỏ. CHỈ QUẢN LÝ SESSION, KHÔNG TƯƠNG TÁC TỒN KHO DB.
     */
    private void addToCart(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession();
        Cart cart = getCart(session);
        String flow = req.getParameter("flow"); 
        String idParam = (req.getParameter("id") != null) ? req.getParameter("id") : req.getParameter("productId");
        int id = parseInt(idParam, 0);
        int requestedQty = Math.max(1, parseInt(req.getParameter("qty"), 1));

        if (id <= 0) {
            session.setAttribute("MSG", "Không lấy được mã sản phẩm.");
            resp.sendRedirect(req.getContextPath() + "/");
            return;
        }

        try {
            Product p = productsModel.findById(id);
            if (p == null) {
                session.setAttribute("MSG", "Không tìm thấy sản phẩm id=" + id);
                resp.sendRedirect(req.getContextPath() + "/");
                return;
            }

            int stock = p.getStockQuantity();
            int currentCartQty = cart.getQuantity(id); 
            int maxAddableQty = stock - currentCartQty; 
            
            if (stock <= 0) {
                 session.setAttribute("MSG", "Rất tiếc, sản phẩm **" + p.getProductName() + "** đã hết hàng.");
                String back = req.getHeader("Referer");
resp.sendRedirect(back != null ? back : (req.getContextPath() + "/cart.jsp"));
                 return;
            }

            if (maxAddableQty <= 0) {
                session.setAttribute("MSG", "Bạn đã có **" + currentCartQty + "** sản phẩm. Tồn kho không đủ để thêm.");
               String back = req.getHeader("Referer");
resp.sendRedirect(back != null ? back : (req.getContextPath() + "/cart.jsp"));
                return;
            }
            
            int actualAddQty = Math.min(requestedQty, maxAddableQty); 
            
            if (actualAddQty <= 0) {
                session.setAttribute("MSG", "Vui lòng chọn số lượng lớn hơn 0.");
               String back = req.getHeader("Referer");
resp.sendRedirect(back != null ? back : (req.getContextPath() + "/cart.jsp"));
                return;
            }

            CartItem item = new CartItem(
                    p.getProductId(),
                    p.getProductName(),
                    p.getPrice().doubleValue(),
                    actualAddQty, 
                    p.getImage()
            );
            cart.add(item); 
            
            session.setAttribute("MSG", "Đã thêm vào giỏ: **" + p.getProductName() + "** × **" + actualAddQty + "**");

            if ("buyNow".equalsIgnoreCase(flow)) {
                resp.sendRedirect(req.getContextPath() + "/checkout");
            } else {
                String back = req.getHeader("Referer");
                resp.sendRedirect(back != null ? back : (req.getContextPath() + "/cart.jsp"));
            }

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("MSG", "Lỗi thêm giỏ: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/");
        }
    }

    /* ----------------- HTTP ----------------- */

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        HttpSession session = req.getSession();
        String path = req.getPathInfo();
        
        if ("/add".equalsIgnoreCase(path)) {
            addToCart(req, resp);
            return;
        }
        
        getCart(session); 

        req.getRequestDispatcher("/cart.jsp").forward(req, resp);
    }

    // POST: action=add|update|remove|clear
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession();
        Cart cart = getCart(session);

        String action = req.getParameter("action");
        String back = req.getHeader("Referer");

        if ("add".equalsIgnoreCase(action)) {
            addToCart(req, resp);
            return;
        } 
        
        else if ("update".equalsIgnoreCase(action)) {
            int id = parseInt(req.getParameter("id"), 0);
            int newQty = parseInt(req.getParameter("qty"), 0); 
            
            if (id <= 0 || newQty < 0) {
                session.setAttribute("MSG", "Dữ liệu cập nhật không hợp lệ.");
                resp.sendRedirect(back != null ? back : (req.getContextPath() + "/cart.jsp"));
                return;
            }

            try {
                Product p = productsModel.findById(id);
                if (p == null) {
                    session.setAttribute("MSG", "Không tìm thấy sản phẩm cần cập nhật.");
                    resp.sendRedirect(back != null ? back : (req.getContextPath() + "/cart.jsp"));
                    return;
                }
                
                // Giới hạn số lượng mới không được vượt quá tồn kho thực tế
                if (newQty > p.getStockQuantity()) {
                    newQty = p.getStockQuantity(); 
                    session.setAttribute("MSG", "Số lượng vượt quá tồn kho. Đã đặt lại thành **" + newQty + "**.");
                }
                
                // Cập nhật giỏ hàng (sử dụng updateQuantity đã sửa lỗi biên dịch)
                cart.updateQuantity(id, newQty); 
                
                if (newQty > 0) {
                    if (session.getAttribute("MSG") == null || ((String)session.getAttribute("MSG")).contains("hết hàng")) {
                        session.setAttribute("MSG", "Đã cập nhật số lượng sản phẩm.");
                    }
                } else {
                     session.setAttribute("MSG", "Đã xóa sản phẩm khỏi giỏ hàng.");
                }
                
            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("MSG", "Lỗi cập nhật giỏ hàng: " + e.getMessage());
            }
        }
        
        else if ("remove".equalsIgnoreCase(action)) {
            int id = parseInt(req.getParameter("id"), 0);
            
            if (id > 0) {
                cart.remove(id); 
                session.setAttribute("MSG", "Đã xóa 1 sản phẩm khỏi giỏ.");
            } else {
                 session.setAttribute("MSG", "Không tìm thấy sản phẩm để xóa.");
            }
            
        } else if ("clear".equalsIgnoreCase(action)) {
            cart.clear(); 
            session.setAttribute("MSG", "Đã xóa toàn bộ giỏ hàng.");
            
        } else {
            session.setAttribute("MSG", "Hành động không hợp lệ.");
        }

        resp.sendRedirect(back != null ? back : (req.getContextPath() + "/cart.jsp"));
    }
}