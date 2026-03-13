package com.foodapp.controller;

import com.foodapp.dto.request.AddressRequest;
import com.foodapp.entity.Address;
import com.foodapp.entity.User;
import com.foodapp.exception.ResourceNotFoundException;
import com.foodapp.repository.AddressRepository;
import com.foodapp.repository.UserRepository;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/addresses")
@RequiredArgsConstructor
public class AddressController {

    private final AddressRepository addressRepository;
    private final UserRepository userRepository;

    private User getUser(Principal principal) {
        return userRepository.findByEmail(principal.getName())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
    }

    @GetMapping
    public ResponseEntity<List<Address>> getAddresses(Principal principal) {
        return ResponseEntity.ok(addressRepository.findByUserId(getUser(principal).getId()));
    }

    @PostMapping
    public ResponseEntity<Address> addAddress(Principal principal,
            @Valid @RequestBody AddressRequest request) {
        User user = getUser(principal);
        if (request.getIsDefault()) {
            // Unset other defaults
            addressRepository.findByUserIdAndIsDefaultTrue(user.getId())
                    .ifPresent(a -> {
                        a.setIsDefault(false);
                        addressRepository.save(a);
                    });
        }
        Address address = Address.builder()
                .user(user)
                .label(request.getLabel())
                .addressLine(request.getAddressLine())
                .city(request.getCity())
                .state(request.getState())
                .pincode(request.getPincode())
                .latitude(request.getLatitude())
                .longitude(request.getLongitude())
                .isDefault(request.getIsDefault())
                .build();
        return ResponseEntity.status(HttpStatus.CREATED).body(addressRepository.save(address));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Map<String, String>> deleteAddress(
            @PathVariable Long id, Principal principal) {
        Address address = addressRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Address not found"));
        if (!address.getUser().getId().equals(getUser(principal).getId())) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).build();
        }
        addressRepository.delete(address);
        return ResponseEntity.ok(Map.of("message", "Address deleted"));
    }
}
