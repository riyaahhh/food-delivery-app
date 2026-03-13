package com.foodapp.dto.request;

import com.foodapp.entity.enums.PaymentMethod;
import jakarta.validation.constraints.*;
import lombok.Data;

@Data
public class PlaceOrderRequest {
    @NotNull(message = "Address is required")
    private Long deliveryAddressId;

    @NotNull(message = "Payment method is required")
    private PaymentMethod paymentMethod;

    private String couponCode;
    private String specialInstructions;
}
