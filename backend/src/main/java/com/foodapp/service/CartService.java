package com.foodapp.service;

import com.foodapp.dto.request.CartItemRequest;
import com.foodapp.entity.*;
import com.foodapp.exception.BadRequestException;
import com.foodapp.exception.ResourceNotFoundException;
import com.foodapp.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class CartService {

    private final CartRepository cartRepository;
    private final CartItemRepository cartItemRepository;
    private final UserRepository userRepository;
    private final MenuItemRepository menuItemRepository;
    private final RestaurantRepository restaurantRepository;

    @Transactional
    public Cart getOrCreateCart(Long userId) {
        return cartRepository.findByUserId(userId).orElseGet(() -> {
            User user = userRepository.findById(userId)
                    .orElseThrow(() -> new ResourceNotFoundException("User not found"));
            Cart cart = Cart.builder().user(user).build();
            return cartRepository.save(cart);
        });
    }

    @Transactional
    public Cart addItem(Long userId, CartItemRequest request) {
        MenuItem menuItem = menuItemRepository.findById(request.getMenuItemId())
                .orElseThrow(() -> new ResourceNotFoundException("Menu item not found"));

        if (!menuItem.getIsAvailable()) {
            throw new BadRequestException("Item is currently unavailable");
        }

        Cart cart = getOrCreateCart(userId);

        // Clear cart if switching restaurant
        if (cart.getRestaurant() != null &&
                !cart.getRestaurant().getId().equals(menuItem.getRestaurant().getId())) {
            cart.getCartItems().clear();
        }
        cart.setRestaurant(menuItem.getRestaurant());

        Optional<CartItem> existing = cart.getCartItems().stream()
                .filter(ci -> ci.getMenuItem().getId().equals(request.getMenuItemId()))
                .findFirst();

        if (existing.isPresent()) {
            existing.get().setQuantity(existing.get().getQuantity() + request.getQuantity());
        } else {
            CartItem newItem = CartItem.builder()
                    .cart(cart)
                    .menuItem(menuItem)
                    .quantity(request.getQuantity())
                    .unitPrice(menuItem.getPrice())
                    .build();
            cart.getCartItems().add(newItem);
        }

        return cartRepository.save(cart);
    }

    @Transactional
    public Cart updateItemQuantity(Long userId, Long menuItemId, Integer quantity) {
        Cart cart = cartRepository.findByUserId(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Cart not found"));

        if (quantity <= 0) {
            cart.getCartItems().removeIf(ci -> ci.getMenuItem().getId().equals(menuItemId));
        } else {
            cart.getCartItems().stream()
                    .filter(ci -> ci.getMenuItem().getId().equals(menuItemId))
                    .findFirst()
                    .ifPresent(ci -> ci.setQuantity(quantity));
        }

        if (cart.getCartItems().isEmpty()) {
            cart.setRestaurant(null);
        }

        return cartRepository.save(cart);
    }

    @Transactional
    public void clearCart(Long userId) {
        cartRepository.findByUserId(userId).ifPresent(cart -> {
            cart.getCartItems().clear();
            cart.setRestaurant(null);
            cartRepository.save(cart);
        });
    }

    public BigDecimal calculateSubtotal(Cart cart) {
        return cart.getCartItems().stream()
                .map(ci -> ci.getUnitPrice().multiply(BigDecimal.valueOf(ci.getQuantity())))
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }
}
