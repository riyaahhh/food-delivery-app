package com.foodapp.controller;

import com.foodapp.dto.request.PlaceOrderRequest;
import com.foodapp.entity.Order;
import com.foodapp.entity.User;
import com.foodapp.entity.enums.OrderStatus;
import com.foodapp.repository.UserRepository;
import com.foodapp.service.OrderService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.List;

@RestController
@RequestMapping("/api/orders")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;
    private final UserRepository userRepository;

    private Long getUserId(Principal principal) {
        return userRepository.findByEmail(principal.getName())
                .map(User::getId)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }

    @PostMapping
    public ResponseEntity<Order> placeOrder(Principal principal,
            @Valid @RequestBody PlaceOrderRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(orderService.placeOrder(getUserId(principal), request));
    }

    @GetMapping
    public ResponseEntity<List<Order>> myOrders(Principal principal) {
        return ResponseEntity.ok(orderService.getUserOrders(getUserId(principal)));
    }

    @GetMapping("/{id}")
    public ResponseEntity<Order> getOrder(Principal principal, @PathVariable Long id) {
        return ResponseEntity.ok(orderService.getOrderById(id, getUserId(principal)));
    }

    // Admin endpoint to update order status
    @PatchMapping("/{id}/status")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Order> updateStatus(@PathVariable Long id,
            @RequestBody java.util.Map<String, String> body) {
        OrderStatus status = OrderStatus.valueOf(body.get("status"));
        return ResponseEntity.ok(orderService.updateOrderStatus(id, status));
    }
}
