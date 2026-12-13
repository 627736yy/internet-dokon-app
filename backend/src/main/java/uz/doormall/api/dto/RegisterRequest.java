
package uz.doormall.api.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public class RegisterRequest {

    @NotBlank(message = "Ism kiritilishi shart")
    @Size(max = 100, message = "Ism 100 ta belgidan oshmasligi kerak")
    private String fullName;

    @NotBlank(message = "Email kiritilishi shart")
    @Email(message = "Email formati noto'g'ri")
    @Size(max = 150, message = "Email juda uzun")
    private String email;

    @NotBlank(message = "Parol kiritilishi shart")
    @Size(min = 8, max = 64,
          message = "Parol 8 dan 64 tagacha belgidan iborat bo'lishi kerak")
    private String password;

    public String getFullName() {
        return fullName;
    }

    public void setFullName(String fullName) {
        this.fullName = fullName;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }
}
