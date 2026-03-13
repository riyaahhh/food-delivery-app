package com.foodapp.controller;

import com.foodapp.service.PaymentService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/payments")
@RequiredArgsConstructor
public class PaymentController {

    private final PaymentService paymentService;

    /**
     * POST /api/payments/razorpay/create?orderId=123
     * Returns razorpay_order_id, key_id, amount needed by Flutter Razorpay SDK
     */
    @PostMapping("/razorpay/create")
    public ResponseEntity<Map<String, Object>> createRazorpayOrder(
            @RequestParam Long orderId) {
        return ResponseEntity.ok(paymentService.createRazorpayOrder(orderId));
    }

    /**
     * POST /api/payments/razorpay/verify
     * Called after Razorpay SDK confirms payment on Flutter side
     */
    @PostMapping("/razorpay/verify")
    public ResponseEntity<Map<String, String>> verifyPayment(
            @RequestBody Map<String, String> body) {
        paymentService.verifyPayment(
                body.get("razorpay_order_id"),
                body.get("razorpay_payment_id"),
                body.get("razorpay_signature"));
        return ResponseEntity.ok(Map.of("message", "Payment verified successfully"));
    }
}
