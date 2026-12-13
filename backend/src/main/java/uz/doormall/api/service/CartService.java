package uz.doormall.api.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import uz.doormall.api.entity.CartItem;
import uz.doormall.api.entity.Product;
import uz.doormall.api.entity.User;
import uz.doormall.api.repository.CartItemRepository;
import uz.doormall.api.repository.ProductRepository;
import uz.doormall.api.repository.UserRepository;

import java.util.List;

@Service
public class CartService {

    private final CartItemRepository cartItemRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;

    public CartService(
            CartItemRepository cartItemRepository,
            ProductRepository productRepository,
            UserRepository userRepository) {

        this.cartItemRepository = cartItemRepository;
        this.productRepository = productRepository;
        this.userRepository = userRepository;
    }

    // MAHSULOTNI SAVATCHAGA QO'SHISH
    @Transactional
    public CartItem addToCart(
            String email,
            Long productId,
            Integer quantity) {

        if (quantity == null || quantity <= 0) {
            throw new RuntimeException(
                    "Mahsulot miqdori 0 dan katta bo'lishi kerak"
            );
        }

        User user = userRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RuntimeException("Foydalanuvchi topilmadi"));

        Product product = productRepository.findById(productId)
                .orElseThrow(() ->
                        new RuntimeException("Mahsulot topilmadi"));

        if (product.getStockQuantity() < quantity) {
            throw new RuntimeException(
                    "Omborda yetarli mahsulot mavjud emas"
            );
        }

        CartItem cartItem = cartItemRepository
                .findByUserIdAndProductId(user.getId(), productId)
                .orElse(null);

        if (cartItem != null) {
            int newQuantity = cartItem.getQuantity() + quantity;

            if (newQuantity > product.getStockQuantity()) {
                throw new RuntimeException(
                        "Omborda yetarli mahsulot mavjud emas"
                );
            }

            cartItem.setQuantity(newQuantity);

        } else {
            cartItem = new CartItem();
            cartItem.setUser(user);
            cartItem.setProduct(product);
            cartItem.setQuantity(quantity);
        }

        return cartItemRepository.save(cartItem);
    }

    // SAVATCHANI OLISH
    public List<CartItem> getCart(String email) {

        User user = userRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RuntimeException("Foydalanuvchi topilmadi"));

        return cartItemRepository.findByUserId(user.getId());
    }

    // MAHSULOT MIQDORINI O'ZGARTIRISH
    @Transactional
    public CartItem updateQuantity(
            String email,
            Long cartItemId,
            Integer quantity) {

        if (quantity == null || quantity <= 0) {
            throw new RuntimeException(
                    "Mahsulot miqdori 0 dan katta bo'lishi kerak"
            );
        }

        User user = userRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RuntimeException("Foydalanuvchi topilmadi"));

        CartItem cartItem = cartItemRepository.findById(cartItemId)
                .orElseThrow(() ->
                        new RuntimeException("Savatcha mahsuloti topilmadi"));

        if (!cartItem.getUser().getId().equals(user.getId())) {
            throw new RuntimeException(
                    "Bu savatcha mahsuloti sizga tegishli emas"
            );
        }

        if (quantity > cartItem.getProduct().getStockQuantity()) {
            throw new RuntimeException(
                    "Omborda yetarli mahsulot mavjud emas"
            );
        }

        cartItem.setQuantity(quantity);

        return cartItemRepository.save(cartItem);
    }

    // SAVATCHADAN MAHSULOTNI O'CHIRISH
    @Transactional
    public void removeFromCart(String email, Long cartItemId) {

        User user = userRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RuntimeException("Foydalanuvchi topilmadi"));

        CartItem cartItem = cartItemRepository.findById(cartItemId)
                .orElseThrow(() ->
                        new RuntimeException("Savatcha mahsuloti topilmadi"));

        if (!cartItem.getUser().getId().equals(user.getId())) {
            throw new RuntimeException(
                    "Bu savatcha mahsuloti sizga tegishli emas"
            );
        }

        cartItemRepository.delete(cartItem);
    }

    // SAVATCHANI TOZALASH
    @Transactional
    public void clearCart(String email) {

        User user = userRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RuntimeException("Foydalanuvchi topilmadi"));

        cartItemRepository.deleteByUserId(user.getId());
    }
}
