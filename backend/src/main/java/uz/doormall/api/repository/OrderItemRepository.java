
package uz.doormall.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import uz.doormall.api.entity.OrderItem;

public interface OrderItemRepository extends JpaRepository<OrderItem, Long> {
}
