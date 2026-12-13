package uz.doormall.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import uz.doormall.api.entity.CartItem;

import java.util.List;
import java.util.Optional;

public interface CartItemRepository
        extends JpaRepository<CartItem, Long> {

    // Foydalanuvchining barcha savatcha mahsulotlari
    List<CartItem> findByUserId(Long userId);

    // Foydalanuvchining savatchasidan muayyan mahsulotni topish
    Optional<CartItem> findByUserIdAndProductId(
            Long userId,
            Long productId
    );

    // Foydalanuvchining savatchasidagi barcha mahsulotlarni o'chirish
    void deleteByUserId(Long userId);
}
