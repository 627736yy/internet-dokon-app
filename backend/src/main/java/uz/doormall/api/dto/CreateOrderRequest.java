
package uz.doormall.api.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public class CreateOrderRequest {

    @NotBlank(message = "Yetkazib berish manzili kiritilishi shart")
    @Size(max = 500, message = "Manzil 500 ta belgidan oshmasligi kerak")
    private String deliveryAddress;

    @NotBlank(message = "Telefon raqami kiritilishi shart")
    @Pattern(
        regexp = "^\\+?[0-9]{9,15}$",
        message = "Telefon raqami formati noto'g'ri"
    )
    private String phone;

    public String getDeliveryAddress() {
        return deliveryAddress;
    }

    public void setDeliveryAddress(String deliveryAddress) {
        this.deliveryAddress = deliveryAddress;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }
}
