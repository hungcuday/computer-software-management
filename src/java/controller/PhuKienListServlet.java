package controller;

import Entity.Product;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.ProductsModel;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.*;
import java.util.stream.Collectors;

@WebServlet("/phu-kien")
public class PhuKienListServlet extends HttpServlet {

    // ====== NHÓM DANH MỤC ======
    private static final Set<String> CATE_PHUKIEN = Set.of(
            "mouse","keyboard","headset","headphone","monitor",
            "speaker","webcam","microphone","mic","mousepad","usb","hub"
    );
    private static final Set<String> CATE_LINHKIEN = Set.of(
            "cpu","mainboard","motherboard","ram","memory",
            "storage","ssd","hdd","gpu","vga","psu","power",
            "case","chassis","cooler","fan"
    );

    private static String kindOf(String category) {
        String c = category == null ? "" : category.trim().toLowerCase();
        if ("laptop".equals(c))               return "laptop";
        if (CATE_PHUKIEN.contains(c))         return "phukien";
        if (CATE_LINHKIEN.contains(c))        return "linhkien";
        // fallback: đoán theo từ khóa phổ biến
        if (c.contains("mouse") || c.contains("keyboard") || c.contains("head"))
            return "phukien";
        if (c.contains("gpu") || c.contains("vga") || c.contains("ssd") ||
            c.contains("psu") || c.contains("case") || c.contains("ram"))
            return "linhkien";
        return "khac";
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        // ---- Tham số lọc/sort/phân trang
        String q      = trim(req.getParameter("q"));          // tìm theo tên
        String brand  = trim(req.getParameter("brand"));      // hãng
        Integer min   = parseInt(req.getParameter("min"));    // giá từ (VND)
        Integer max   = parseInt(req.getParameter("max"));    // giá đến (VND)
        String sort   = orDefault(trim(req.getParameter("sort")), "newest"); // price_asc | price_desc | newest
        String kind   = orDefault(trim(req.getParameter("kind")), "all");    // phukien | linhkien | all

        int page      = parseIntOrDefault(req.getParameter("page"), 1);
        int size      = parseIntOrDefault(req.getParameter("size"), 12);

        try (ProductsModel dao = new ProductsModel()) {
            // 1) Lấy tất cả và phân loại
            List<Product> all = dao.findAll();

            List<Product> peripherals = new ArrayList<>();
            List<Product> components  = new ArrayList<>();

            for (Product p : all) {
                String k = kindOf(p.getCategory());
                if ("phukien".equals(k))   peripherals.add(p);
                if ("linhkien".equals(k))  components.add(p);
            }

            // 2) Áp dụng filter chung cho 2 nhóm
            peripherals = applyFilters(peripherals, q, brand, min, max, sort);
            components  = applyFilters(components , q, brand, min, max, sort);

            // 3) Nếu người dùng chọn kind cụ thể → chỉ phân trang nhóm đó
            List<Product> pageItems;
            int total, totalPages;
            if ("phukien".equalsIgnoreCase(kind)) {
                total = peripherals.size();
                pageItems = paginate(peripherals, page, size);
            } else if ("linhkien".equalsIgnoreCase(kind)) {
                total = components.size();
                pageItems = paginate(components, page, size);
            } else {
                // all: gộp 2 nhóm để phân trang danh sách chung (nếu cần)
                List<Product> merged = new ArrayList<>();
                merged.addAll(peripherals);
                merged.addAll(components);
                merged = sortList(merged, sort);
                total = merged.size();
                pageItems = paginate(merged, page, size);
            }
            totalPages = (int) Math.ceil(total / (double) size);

            // 4) Gán attribute
            req.setAttribute("peripherals", peripherals);   // danh sách đã lọc (full) cho section "Phụ kiện"
            req.setAttribute("components",  components);    // danh sách đã lọc (full) cho section "Linh kiện"
            req.setAttribute("items",       pageItems);     // nếu bạn muốn hiển thị một list chung theo kind
            req.setAttribute("total",       total);
            req.setAttribute("totalPages",  totalPages);
            req.setAttribute("page",        page);
            req.setAttribute("size",        size);

            // giữ lại filter để fill lại form
            req.setAttribute("q", q);
            req.setAttribute("brand", brand);
            req.setAttribute("min", min);
            req.setAttribute("max", max);
            req.setAttribute("sort", sort);
            req.setAttribute("kind", kind);

            // 5) Forward
            req.getRequestDispatcher("/phukien.jsp").forward(req, resp);

        } catch (SQLException | ClassNotFoundException e) {
            throw new ServletException("Không thể tải danh sách phụ kiện/linh kiện", e);
        }
    }

    // ========= Helpers =========

    private static String trim(String s){ return s == null ? null : s.trim(); }
    private static String orDefault(String s, String d){ return (s==null || s.isEmpty()) ? d : s; }

    private static Integer parseInt(String s){
        try { return s == null ? null : Integer.valueOf(s.trim()); }
        catch (Exception e){ return null; }
    }
    private static int parseIntOrDefault(String s, int d){
        try { return Integer.parseInt(s.trim()); }
        catch (Exception e){ return d; }
    }

    private static List<Product> applyFilters(List<Product> list, String q, String brand,
                                              Integer min, Integer max, String sort){
        List<Product> res = new ArrayList<>(list);

        if (q != null && !q.isEmpty()) {
            String kw = q.toLowerCase();
            res = res.stream()
                    .filter(p -> p.getProductName()!=null &&
                                 p.getProductName().toLowerCase().contains(kw))
                    .collect(Collectors.toList());
        }
        if (brand != null && !brand.isEmpty()) {
            res = res.stream()
                    .filter(p -> p.getBrand()!=null && p.getBrand().equalsIgnoreCase(brand))
                    .collect(Collectors.toList());
        }
        if (min != null) {
            BigDecimal minVal = BigDecimal.valueOf(min);
            res = res.stream()
                    .filter(p -> p.getPrice()!=null && p.getPrice().compareTo(minVal) >= 0)
                    .collect(Collectors.toList());
        }
        if (max != null) {
            BigDecimal maxVal = BigDecimal.valueOf(max);
            res = res.stream()
                    .filter(p -> p.getPrice()!=null && p.getPrice().compareTo(maxVal) <= 0)
                    .collect(Collectors.toList());
        }
        return sortList(res, sort);
    }

    private static List<Product> sortList(List<Product> list, String sort){
        if ("price_asc".equalsIgnoreCase(sort)) {
            list.sort(Comparator.comparing(Product::getPrice, Comparator.nullsLast(BigDecimal::compareTo)));
        } else if ("price_desc".equalsIgnoreCase(sort)) {
            list.sort(Comparator.comparing(Product::getPrice, Comparator.nullsLast(BigDecimal::compareTo)).reversed());
        } else { // newest
            list.sort(Comparator.comparing(Product::getProductId).reversed());
        }
        return list;
    }

    private static List<Product> paginate(List<Product> src, int page, int size){
        int total = src.size();
        page = Math.max(page, 1);
        size = Math.max(size, 1);
        int from = (page - 1) * size;
        int to   = Math.min(from + size, total);
        return from >= total ? List.of() : src.subList(from, to);
    }
}
