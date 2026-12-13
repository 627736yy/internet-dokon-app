package uz.doormall.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import uz.doormall.api.entity.Category;

public interface CategoryRepository extends JpaRepository<Category, Long> {

    boolean existsByName(String name);
}
