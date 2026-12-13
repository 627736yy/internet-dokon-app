
package uz.doormall.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import uz.doormall.api.entity.Order;

import java.util.List;
import java.util.Optional;

public interface OrderRepository extends JpaRepository<Order, Long> {

    // Foydalanuvchining buyurtmalari
    List<Order> findByUserIdOrderByCreatedAtDesc(Long userId);

    // Bitta foydalanuvchining bitta buyurtmasi
    Optional<Order> findByIdAndUserId(Long id, Long userId);

    // ADMIN uchun barcha buyurtmalar
    List<Order> findAllByOrderByCreatedAtDesc();
}
