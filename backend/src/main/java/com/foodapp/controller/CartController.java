package com.foodapp.controller;

import com.foodapp.dto.request.CartItemRequest;
import com.foodapp.entity.Cart;
import com.foodapp.entity.User;
import com.foodapp.repository.UserRepository;
import com.foodapp.service.CartService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.Map;

@RestController
@RequestMapping("/api/cart")
@RequiredArgsConstructor
public class CartController {

    private final CartService cartService;
    private final UserRepository userRepository;

    private Long getUserId(Principal principal) {
        return userRepository.findByEmail(principal.getName())
                .map(User::getId)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }

    @GetMapping
    public ResponseEntity<Cart> getCart(Principal principal) {
        return ResponseEntity.ok(cartService.getOrCreateCart(getUserId(principal)));
    }

    @PostMapping("/items")
    public ResponseEntity<Cart> addItem(Principal principal,
            @Valid @RequestBody CartItemRequest request) {
        return ResponseEntity.ok(cartService.addItem(getUserId(principal), request));
    }

    @PutMapping("/items/{menuItemId}")
    public ResponseEntity<Cart> updateItem(Principal principal,
            @PathVariable Long menuItemId,
            @RequestBody Map<String, Integer> body) {
        return ResponseEntity.ok(
                cartService.updateItemQuantity(getUserId(principal), menuItemId, body.get("quantity")));
    }

    @DeleteMapping("/items/{menuItemId}")
    public ResponseEntity<Cart> removeItem(Principal principal, @PathVariable Long menuItemId) {
        return ResponseEntity.ok(
                cartService.updateItemQuantity(getUserId(principal), menuItemId, 0));
    }

    @DeleteMapping
    public ResponseEntity<Map<String, String>> clearCart(Principal principal) {
        cartService.clearCart(getUserId(principal));
        return ResponseEntity.ok(Map.of("message", "Cart cleared"));
    }
}
