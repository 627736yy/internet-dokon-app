package uz.doormall.api.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import uz.doormall.api.entity.Order;
import uz.doormall.api.entity.OrderItem;
import uz.doormall.api.service.OrderService;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/orders")
@CrossOrigin(origins = "*")
public class AdminOrderController {

    private final OrderService orderService;

    public AdminOrderController(OrderService orderService) {
        this.orderService = orderService;
    }

    // ADMIN: BARCHA BUYURTMALAR
    @GetMapping
    public ResponseEntity<?> getAllOrders() {

        List<Map<String, Object>> orders = orderService
                .getAllOrders()
                .stream()
                .map(this::convertOrder)
                .toList();

        return ResponseEntity.ok(Map.of(
                "orders", orders
        ));
    }


    // ADMIN: BUYURTMA STATUSINI O'ZGARTIRISH
    @PutMapping("/{id}/status")
    public ResponseEntity<?> updateOrderStatus(
            @PathVariable Long id,
            @RequestBody Map<String, String> request) {

        try {
            String status = request.get("status");

            if (status == null || status.isBlank()) {
                return ResponseEntity.badRequest().body(
                        Map.of("error", "Status kiritilishi kerak")
                );
            }

            Order order = orderService.updateOrderStatus(
                    id,
                    status.toUpperCase()
            );

            return ResponseEntity.ok(Map.of(
                    "message", "Buyurtma statusi o'zgartirildi",
                    "orderId", order.getId(),
                    "status", order.getStatus()
            ));

        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(
                    Map.of("error", e.getMessage())
            );
        }
    }


    // BUYURTMANI JSON KO'RINISHIGA O'GIRISH
    private Map<String, Object> convertOrder(Order order) {

        List<Map<String, Object>> items = order.getItems()
                .stream()
                .map(item -> Map.<String, Object>of(
                        "productId", item.getProduct().getId(),
                        "productName", item.getProduct().getName(),
                        "imageUrl", item.getProduct().getImageUrl(),
                        "price", item.getPrice(),
                        "quantity", item.getQuantity(),
                        "subtotal", item.getPrice().multiply(
                                BigDecimal.valueOf(item.getQuantity())
                        )
                ))
                .toList();

        return Map.of(
                "id", order.getId(),
                "userId", order.getUser().getId(),
                "userEmail", order.getUser().getEmail(),
                "userFullName", order.getUser().getFullName(),
                "totalPrice", order.getTotalPrice(),
                "status", order.getStatus(),
                "deliveryAddress", order.getDeliveryAddress(),
                "phone", order.getPhone() == null ? "" : order.getPhone(),
                "createdAt", order.getCreatedAt().toString(),
                "items", items
        );
    }
}