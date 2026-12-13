
package uz.doormall.api.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import uz.doormall.api.dto.CreateOrderRequest;
import uz.doormall.api.entity.*;
import uz.doormall.api.repository.*;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@Service
public class OrderService {

    private final OrderRepository orderRepository;
    private final OrderItemRepository orderItemRepository;
    private final UserRepository userRepository;
    private final CartItemRepository cartItemRepository;

    public OrderService(
            OrderRepository orderRepository,
            OrderItemRepository orderItemRepository,
            UserRepository userRepository,
            CartItemRepository cartItemRepository) {

        this.orderRepository = orderRepository;
        this.orderItemRepository = orderItemRepository;
        this.userRepository = userRepository;
        this.cartItemRepository = cartItemRepository;
    }

    // YANGI BUYURTMA YARATISH
    @Transactional
    public Order createOrder(String email, CreateOrderRequest request) {

        User user = userRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RuntimeException("Foydalanuvchi topilmadi"));

        List<CartItem> cartItems =
                cartItemRepository.findByUserId(user.getId());

        if (cartItems.isEmpty()) {
            throw new RuntimeException("Savatcha bo'sh");
        }

        Order order = new Order();
        order.setUser(user);
        order.setDeliveryAddress(request.getDeliveryAddress());
        order.setPhone(request.getPhone());

        BigDecimal totalPrice = BigDecimal.ZERO;
        List<OrderItem> orderItems = new ArrayList<>();

        for (CartItem cartItem : cartItems) {

            Product product = cartItem.getProduct();

            if (product.getStockQuantity() < cartItem.getQuantity()) {
                throw new RuntimeException(
                        product.getName()
                        + " mahsulotidan yetarli miqdor mavjud emas");
            }

            BigDecimal itemTotal = product.getPrice()
                    .multiply(BigDecimal.valueOf(cartItem.getQuantity()));

            totalPrice = totalPrice.add(itemTotal);

            OrderItem orderItem = new OrderItem();
            orderItem.setOrder(order);
            orderItem.setProduct(product);
            orderItem.setQuantity(cartItem.getQuantity());
            orderItem.setPrice(product.getPrice());

            orderItems.add(orderItem);

            // Ombordagi mahsulot sonini kamaytirish
            product.setStockQuantity(
                    product.getStockQuantity() - cartItem.getQuantity()
            );
        }

        order.setTotalPrice(totalPrice);
        order.getItems().addAll(orderItems);

        Order savedOrder = orderRepository.save(order);

        // Savatchani tozalash
        cartItemRepository.deleteByUserId(user.getId());

        return savedOrder;
    }

    // FOYDALANUVCHINING BARCHA BUYURTMALARI
    public List<Order> getMyOrders(String email) {

        User user = userRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RuntimeException("Foydalanuvchi topilmadi"));

        return orderRepository
                .findByUserIdOrderByCreatedAtDesc(user.getId());
    }


    // ADMIN: BARCHA FOYDALANUVCHILARNING BUYURTMALARI
    public List<Order> getAllOrders() {
        return orderRepository.findAllByOrderByCreatedAtDesc();
    }


    // BITTA BUYURTMANI ID ORQALI OLISH
    public Order getOrderById(String email, Long orderId) {

        User user = userRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RuntimeException("Foydalanuvchi topilmadi"));

        return orderRepository.findByIdAndUserId(
                orderId, user.getId()
        ).orElseThrow(() ->
                new RuntimeException("Buyurtma topilmadi"));
    }

    // BUYURTMANI BEKOR QILISH
    @Transactional
    public Order cancelOrder(String email, Long orderId) {

        User user = userRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RuntimeException("Foydalanuvchi topilmadi"));

        Order order = orderRepository.findByIdAndUserId(
                orderId, user.getId()
        ).orElseThrow(() ->
                new RuntimeException("Buyurtma topilmadi"));

        // Faqat PENDING buyurtmani bekor qilish
        if (!"PENDING".equals(order.getStatus())) {
            throw new RuntimeException(
                    "Faqat PENDING holatidagi buyurtmani bekor qilish mumkin"
            );
        }

        // Mahsulotlarni omborga qaytarish
        for (OrderItem item : order.getItems()) {

            Product product = item.getProduct();

            product.setStockQuantity(
                    product.getStockQuantity() + item.getQuantity()
            );
        }

        // Buyurtma holatini o'zgartirish
        order.setStatus("CANCELLED");

        return orderRepository.save(order);
    }

    // ADMIN: BUYURTMA STATUSINI O'ZGARTIRISH
    @Transactional
    public Order updateOrderStatus(Long orderId, String newStatus) {

        Order order = orderRepository.findById(orderId)
                .orElseThrow(() ->
                        new RuntimeException("Buyurtma topilmadi"));

        String currentStatus = order.getStatus();

        boolean validTransition = switch (currentStatus) {
            case "PENDING" ->
                    newStatus.equals("CONFIRMED")
                    || newStatus.equals("CANCELLED");

            case "CONFIRMED" ->
                    newStatus.equals("SHIPPED")
                    || newStatus.equals("CANCELLED");

            case "SHIPPED" ->
                    newStatus.equals("DELIVERED");

            default -> false;
        };

        if (!validTransition) {
            throw new RuntimeException(
                    "Bu statusga o'tish mumkin emas: "
                    + currentStatus + " -> " + newStatus
            );
        }

        // Bekor qilinganda mahsulotlarni omborga qaytarish
        if ("CANCELLED".equals(newStatus)) {
            for (OrderItem item : order.getItems()) {
                Product product = item.getProduct();

                product.setStockQuantity(
                        product.getStockQuantity() + item.getQuantity()
                );
            }
        }

        order.setStatus(newStatus);

        return orderRepository.save(order);
    }

}
