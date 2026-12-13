
package uz.doormall.api.controller;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import uz.doormall.api.dto.CreateOrderRequest;
import uz.doormall.api.entity.Order;
import uz.doormall.api.entity.OrderItem;
import uz.doormall.api.service.OrderService;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/orders")
@CrossOrigin(origins = "*")
public class OrderController {

    private final OrderService orderService;

    public OrderController(OrderService orderService) {
        this.orderService = orderService;
    }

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
                                java.math.BigDecimal.valueOf(item.getQuantity())
                        )
                ))
                .toList();

        return Map.of(
                "id", order.getId(),
                "totalPrice", order.getTotalPrice(),
                "status", order.getStatus(),
                "deliveryAddress", order.getDeliveryAddress(),
                "phone", order.getPhone() == null ? "" : order.getPhone(),
                "createdAt", order.getCreatedAt().toString(),
                "items", items
        );
    }

    @PostMapping
    public ResponseEntity<?> createOrder(
            @Valid @RequestBody CreateOrderRequest request,
            Authentication authentication) {

        try {
            Order order = orderService.createOrder(
                    authentication.getName(), request
            );

            return ResponseEntity.status(HttpStatus.CREATED)
                    .body(Map.of(
                            "message", "Buyurtma muvaffaqiyatli yaratildi",
                            "order", convertOrder(order)
                    ));

        } catch (RuntimeException e) {
            return ResponseEntity.badRequest()
                    .body(Map.of("error", e.getMessage()));
        }
    }

    @GetMapping
    public ResponseEntity<?> getMyOrders(Authentication authentication) {

        List<Map<String, Object>> orders = orderService
                .getMyOrders(authentication.getName())
                .stream()
                .map(this::convertOrder)
                .toList();

        return ResponseEntity.ok(Map.of("orders", orders));
    }

    @GetMapping("/{id}")
    public ResponseEntity<?> getOrderById(
            @PathVariable Long id,
            Authentication authentication) {

        try {
            Order order = orderService.getOrderById(
                    authentication.getName(), id
            );

            return ResponseEntity.ok(convertOrder(order));

        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    @PutMapping("/{id}/cancel")
    public ResponseEntity<?> cancelOrder(
            @PathVariable Long id,
            Authentication authentication) {

        try {
            Order order = orderService.cancelOrder(
                    authentication.getName(), id
            );

            return ResponseEntity.ok(Map.of(
                    "message", "Buyurtma bekor qilindi",
                    "orderId", order.getId(),
                    "status", order.getStatus()
            ));

        } catch (RuntimeException e) {
            return ResponseEntity.badRequest()
                    .body(Map.of("error", e.getMessage()));
        }
    }

}
