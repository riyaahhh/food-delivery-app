package com.foodapp.controller;

import com.foodapp.entity.Restaurant;
import com.foodapp.exception.ResourceNotFoundException;
import com.foodapp.repository.MenuItemRepository;
import com.foodapp.repository.RestaurantRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/restaurants")
@RequiredArgsConstructor
public class RestaurantController {

    private final RestaurantRepository restaurantRepository;
    private final MenuItemRepository menuItemRepository;

    @GetMapping
    public ResponseEntity<List<Restaurant>> getAllRestaurants(
            @RequestParam(required = false) String city,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) Long categoryId) {

        List<Restaurant> restaurants;
        if (search != null && !search.isBlank()) {
            restaurants = restaurantRepository.searchByName(search);
        } else if (categoryId != null) {
            restaurants = restaurantRepository.findByCategoryId(categoryId);
        } else if (city != null && !city.isBlank()) {
            restaurants = restaurantRepository.findByCityIgnoreCaseAndIsActiveTrue(city);
        } else {
            restaurants = restaurantRepository.findByIsActiveTrue();
        }
        return ResponseEntity.ok(restaurants);
    }

    @GetMapping("/{id}")
    public ResponseEntity<Restaurant> getRestaurant(@PathVariable Long id) {
        return ResponseEntity.ok(restaurantRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Restaurant not found")));
    }

    @GetMapping("/{id}/menu")
    public ResponseEntity<?> getMenu(@PathVariable Long id,
            @RequestParam(required = false) Long categoryId) {
        if (categoryId != null) {
            return ResponseEntity.ok(
                    menuItemRepository.findByRestaurantIdAndCategoryIdAndIsAvailableTrue(id, categoryId));
        }
        return ResponseEntity.ok(menuItemRepository.findByRestaurantIdAndIsAvailableTrue(id));
    }
}
