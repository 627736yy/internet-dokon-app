package uz.doormall.api.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import uz.doormall.api.entity.CartItem;
import uz.doormall.api.service.CartService;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/cart")
@CrossOrigin(origins = "*")
public class CartController {

    private final CartService cartService;

    public CartController(CartService cartService) {
        this.cartService = cartService;
    }

    // MAHSULOTNI SAVATCHAGA QO'SHISH
    @PostMapping("/add")
    public ResponseEntity<?> addToCart(
            Authentication authentication,
            @RequestBody Map<String, Object> request) {

        try {
            Long productId = Long.valueOf(
                    request.get("productId").toString()
            );

            Integer quantity = Integer.valueOf(
                    request.get("quantity").toString()
            );

            CartItem item = cartService.addToCart(
                    authentication.getName(),
                    productId,
                    quantity
            );

            return ResponseEntity.ok(Map.of(
                    "message", "Mahsulot savatchaga qo'shildi",
                    "cartItemId", item.getId(),
                    "productId", item.getProduct().getId(),
                    "quantity", item.getQuantity()
            ));

        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(Map.of(
                    "error", e.getMessage()
            ));
        }
    }

    // SAVATCHANI OLISH
    @GetMapping
    public ResponseEntity<?> getCart(
            Authentication authentication) {

        List<CartItem> items = cartService.getCart(
                authentication.getName()
        );

        List<Map<String, Object>> cart = items.stream()
                .map(item -> {
                    Map<String, Object> data = new LinkedHashMap<>();

                    data.put("cartItemId", item.getId());
                    data.put("productId", item.getProduct().getId());
                    data.put("productName", item.getProduct().getName());
                    data.put("imageUrl", item.getProduct().getImageUrl());
                    data.put("price", item.getProduct().getPrice());
                    data.put("quantity", item.getQuantity());

                    BigDecimal subtotal = item.getProduct()
                            .getPrice()
                            .multiply(BigDecimal.valueOf(item.getQuantity()));

                    data.put("subtotal", subtotal);

                    return data;
                })
                .toList();

        BigDecimal total = items.stream()
                .map(item -> item.getProduct().getPrice()
                        .multiply(BigDecimal.valueOf(item.getQuantity())))
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        return ResponseEntity.ok(Map.of(
                "items", cart,
                "totalItems", items.size(),
                "totalPrice", total
        ));
    }

    // MAHSULOT MIQDORINI O'ZGARTIRISH
    @PutMapping("/update/{cartItemId}")
    public ResponseEntity<?> updateQuantity(
            Authentication authentication,
            @PathVariable Long cartItemId,
            @RequestBody Map<String, Integer> request) {

        try {
            CartItem item = cartService.updateQuantity(
                    authentication.getName(),
                    cartItemId,
                    request.get("quantity")
            );

            return ResponseEntity.ok(Map.of(
                    "message", "Mahsulot miqdori yangilandi",
                    "cartItemId", item.getId(),
                    "quantity", item.getQuantity()
            ));

        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(Map.of(
                    "error", e.getMessage()
            ));
        }
    }

    // MAHSULOTNI SAVATCHADAN O'CHIRISH
    @DeleteMapping("/remove/{cartItemId}")
    public ResponseEntity<?> removeFromCart(
            Authentication authentication,
            @PathVariable Long cartItemId) {

        try {
            cartService.removeFromCart(
                    authentication.getName(),
                    cartItemId
            );

            return ResponseEntity.ok(Map.of(
                    "message", "Mahsulot savatchadan o'chirildi"
            ));

        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(Map.of(
                    "error", e.getMessage()
            ));
        }
    }

    // SAVATCHANI TOZALASH
    @DeleteMapping("/clear")
    public ResponseEntity<?> clearCart(
            Authentication authentication) {

        cartService.clearCart(authentication.getName());

        return ResponseEntity.ok(Map.of(
                "message", "Savatcha tozalandi"
        ));
    }
}
