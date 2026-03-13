package com.foodapp.controller;

import com.foodapp.entity.User;
import com.foodapp.exception.ResourceNotFoundException;
import com.foodapp.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.Map;

@RestController
@RequestMapping("/api/users")
@RequiredArgsConstructor
public class UserController {

    private final UserRepository userRepository;

    @GetMapping("/me")
    public ResponseEntity<User> getProfile(Principal principal) {
        return ResponseEntity.ok(userRepository.findByEmail(principal.getName())
                .orElseThrow(() -> new ResourceNotFoundException("User not found")));
    }

    @PatchMapping("/me")
    public ResponseEntity<User> updateProfile(Principal principal,
            @RequestBody Map<String, String> updates) {
        User user = userRepository.findByEmail(principal.getName())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        if (updates.containsKey("name"))
            user.setName(updates.get("name"));
        if (updates.containsKey("phone"))
            user.setPhone(updates.get("phone"));
        if (updates.containsKey("profilePic"))
            user.setProfilePic(updates.get("profilePic"));
        return ResponseEntity.ok(userRepository.save(user));
    }
}
