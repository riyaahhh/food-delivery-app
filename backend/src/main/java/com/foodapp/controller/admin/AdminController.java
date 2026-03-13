package com.foodapp.controller.admin;

import com.foodapp.entity.Order;
import com.foodapp.entity.Restaurant;
import com.foodapp.repository.OrderRepository;
import com.foodapp.repository.RestaurantRepository;
import com.foodapp.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

@Controller
@RequestMapping("/admin")
@RequiredArgsConstructor
public class AdminController {

    private final RestaurantRepository restaurantRepository;
    private final OrderRepository orderRepository;
    private final UserRepository userRepository;

    @GetMapping
    public String dashboard(Model model) {
        model.addAttribute("totalRestaurants", restaurantRepository.count());
        model.addAttribute("totalOrders", orderRepository.count());
        model.addAttribute("totalUsers", userRepository.count());
        model.addAttribute("recentOrders", orderRepository.findAll()
                .stream().limit(10).toList());
        return "admin/dashboard";
    }

    // ─── Restaurants ──────────────────────────────────────────
    @GetMapping("/restaurants")
    public String restaurants(Model model) {
        model.addAttribute("restaurants", restaurantRepository.findAll());
        return "admin/restaurants/list";
    }

    @GetMapping("/restaurants/new")
    public String newRestaurant(Model model) {
        model.addAttribute("restaurant", new Restaurant());
        return "admin/restaurants/form";
    }

    @PostMapping("/restaurants")
    public String saveRestaurant(@ModelAttribute Restaurant restaurant) {
        restaurantRepository.save(restaurant);
        return "redirect:/admin/restaurants";
    }

    @GetMapping("/restaurants/{id}/edit")
    public String editRestaurant(@PathVariable Long id, Model model) {
        model.addAttribute("restaurant", restaurantRepository.findById(id).orElseThrow());
        return "admin/restaurants/form";
    }

    @PostMapping("/restaurants/{id}/delete")
    public String deleteRestaurant(@PathVariable Long id) {
        restaurantRepository.deleteById(id);
        return "redirect:/admin/restaurants";
    }

    // ─── Orders ───────────────────────────────────────────────
    @GetMapping("/orders")
    public String orders(Model model) {
        model.addAttribute("orders", orderRepository.findAll()
                .stream()
                .sorted((a, b) -> b.getCreatedAt().compareTo(a.getCreatedAt()))
                .toList());
        return "admin/orders/list";
    }

    @GetMapping("/orders/{id}")
    public String orderDetail(@PathVariable Long id, Model model) {
        model.addAttribute("order", orderRepository.findById(id).orElseThrow());
        model.addAttribute("statusValues",
                com.foodapp.entity.enums.OrderStatus.values());
        return "admin/orders/detail";
    }

    @PostMapping("/orders/{id}/status")
    public String updateOrderStatus(@PathVariable Long id,
            @RequestParam String status) {
        orderRepository.findById(id).ifPresent(order -> {
            order.setStatus(com.foodapp.entity.enums.OrderStatus.valueOf(status));
            orderRepository.save(order);
        });
        return "redirect:/admin/orders/" + id;
    }
}
