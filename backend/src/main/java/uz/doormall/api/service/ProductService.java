package uz.doormall.api.service;

import org.springframework.stereotype.Service;
import uz.doormall.api.entity.Category;
import uz.doormall.api.entity.Product;
import uz.doormall.api.repository.CategoryRepository;
import uz.doormall.api.repository.ProductRepository;

import java.util.List;

@Service
public class ProductService {

    private final ProductRepository productRepository;
    private final CategoryRepository categoryRepository;

    public ProductService(
            ProductRepository productRepository,
            CategoryRepository categoryRepository) {
        this.productRepository = productRepository;
        this.categoryRepository = categoryRepository;
    }

    public List<Product> getAllProducts() {
        return productRepository.findAll();
    }

    public Product getProductById(Long id) {
        return productRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Mahsulot topilmadi"));
    }

    public List<Product> getProductsByCategory(Long categoryId) {
        return productRepository.findByCategoryId(categoryId);
    }

    public List<Product> searchProducts(String name) {
        return productRepository.findByNameContainingIgnoreCase(name);
    }

    public Product createProduct(Product product) {
        if (product.getName() == null || product.getName().isBlank()) {
            throw new RuntimeException("Mahsulot nomi kiritilishi kerak");
        }

        if (product.getCategory() == null ||
                product.getCategory().getId() == null) {
            throw new RuntimeException("Kategoriya tanlanishi kerak");
        }

        Category category = categoryRepository
                .findById(product.getCategory().getId())
                .orElseThrow(() -> new RuntimeException("Kategoriya topilmadi"));

        product.setCategory(category);

        return productRepository.save(product);
    }

    public Product updateProduct(Long id, Product updatedProduct) {
        Product product = getProductById(id);

        product.setName(updatedProduct.getName());
        product.setDescription(updatedProduct.getDescription());
        product.setPrice(updatedProduct.getPrice());
        product.setImageUrl(updatedProduct.getImageUrl());
        product.setStockQuantity(updatedProduct.getStockQuantity());

        if (updatedProduct.getCategory() != null &&
                updatedProduct.getCategory().getId() != null) {
            Category category = categoryRepository
                    .findById(updatedProduct.getCategory().getId())
                    .orElseThrow(() -> new RuntimeException("Kategoriya topilmadi"));

            product.setCategory(category);
        }

        return productRepository.save(product);
    }

    public void deleteProduct(Long id) {
        Product product = getProductById(id);
        productRepository.delete(product);
    }
}
