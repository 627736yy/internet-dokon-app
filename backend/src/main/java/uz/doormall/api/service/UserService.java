package uz.doormall.api.service;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import uz.doormall.api.entity.User;
import uz.doormall.api.repository.UserRepository;

@Service
public class UserService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public UserService(
            UserRepository userRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    public User register(User user) {
        if (user.getFullName() == null || user.getFullName().isBlank()) {
            throw new RuntimeException("Ism kiritilishi kerak");
        }

        if (user.getEmail() == null || user.getEmail().isBlank()) {
            throw new RuntimeException("Email kiritilishi kerak");
        }

        if (user.getPassword() == null || user.getPassword().length() < 8) {
            throw new RuntimeException("Parol kamida 8 ta belgidan iborat bo'lishi kerak");
        }

        if (userRepository.existsByEmail(user.getEmail())) {
            throw new RuntimeException("Bu email avval ro'yxatdan o'tgan");
        }

        user.setEmail(user.getEmail().trim().toLowerCase());
        user.setPassword(passwordEncoder.encode(user.getPassword()));
        user.setRole("USER");

        return userRepository.save(user);
    }

    public String login(String email, String password) {
        User user = userRepository.findByEmail(email.trim().toLowerCase())
                .orElseThrow(() -> new RuntimeException("Email yoki parol noto'g'ri"));

        if (!passwordEncoder.matches(password, user.getPassword())) {
            throw new RuntimeException("Email yoki parol noto'g'ri");
        }

        return jwtService.generateToken(user.getEmail(), user.getRole());
    }
    public User getUserByEmail(String email) {
    return userRepository.findByEmail(email)
            .orElseThrow(() -> new RuntimeException("Foydalanuvchi topilmadi"));
}
}