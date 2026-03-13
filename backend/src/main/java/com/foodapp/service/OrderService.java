package com.foodapp.service;

import com.foodapp.dto.request.PlaceOrderRequest;
import com.foodapp.entity.*;
import com.foodapp.entity.enums.OrderStatus;
import com.foodapp.entity.enums.PaymentStatus;
import com.foodapp.exception.BadRequestException;
import com.foodapp.exception.ResourceNotFoundException;
import com.foodapp.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class OrderService {

    private static final BigDecimal GST_RATE = new BigDecimal("0.05"); // 5% GST

    private final OrderRepository orderRepository;
    private final CartService cartService;
    private final CartRepository cartRepository;
    private final UserRepository userRepository;
    private final AddressRepository addressRepository;
    private final OfferRepository offerRepository;
    private final PaymentRepository paymentRepository;
    private final NotificationService notificationService;

    @Transactional
    public Order placeOrder(Long userId, PlaceOrderRequest request) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        Cart cart = cartRepository.findByUserId(userId)
                .orElseThrow(() -> new BadRequestException("Cart is empty"));

        if (cart.getCartItems().isEmpty()) {
            throw new BadRequestException("Cannot place order with empty cart");
        }

        Address deliveryAddress = addressRepository.findById(request.getDeliveryAddressId())
                .orElseThrow(() -> new ResourceNotFoundException("Address not found"));

        // Build order items from cart
        BigDecimal subtotal = cartService.calculateSubtotal(cart);
        BigDecimal deliveryCharge = cart.getRestaurant().getDeliveryCharge();
        BigDecimal discount = calculateDiscount(request.getCouponCode(), subtotal);
        BigDecimal gst = subtotal.multiply(GST_RATE).setScale(2, RoundingMode.HALF_UP);
        BigDecimal grandTotal = subtotal.add(gst).add(deliveryCharge).subtract(discount);

        if (grandTotal.compareTo(BigDecimal.ZERO) < 0)
            grandTotal = BigDecimal.ZERO;

        Order order = Order.builder()
                .orderNumber(generateOrderNumber())
                .user(user)
                .restaurant(cart.getRestaurant())
                .deliveryAddress(deliveryAddress)
                .status(OrderStatus.PLACED)
                .subtotal(subtotal)
                .gstAmount(gst)
                .deliveryCharge(deliveryCharge)
                .discountAmount(discount)
                .grandTotal(grandTotal)
                .couponCode(request.getCouponCode())
                .paymentMethod(request.getPaymentMethod())
                .specialInstructions(request.getSpecialInstructions())
                .estimatedDelivery(LocalDateTime.now().plusMinutes(
                        cart.getRestaurant().getAvgDeliveryTime()))
                .build();

        List<OrderItem> orderItems = cart.getCartItems().stream().map(ci -> OrderItem.builder()
                .order(order)
                .menuItem(ci.getMenuItem())
                .name(ci.getMenuItem().getName())
                .quantity(ci.getQuantity())
                .unitPrice(ci.getUnitPrice())
                .totalPrice(ci.getUnitPrice().multiply(BigDecimal.valueOf(ci.getQuantity())))
                .build()).collect(Collectors.toList());
        order.setOrderItems(orderItems);

        // Create payment record
        Payment payment = Payment.builder()
                .order(order)
                .amount(grandTotal)
                .method(request.getPaymentMethod())
                .status(PaymentStatus.PENDING)
                .build();
        order.setPayment(payment);

        Order savedOrder = orderRepository.save(order);

        // Clear cart after order placed
        cartService.clearCart(userId);

        // Send notification
        if (user.getFcmToken() != null) {
            notificationService.sendOrderNotification(
                    user.getFcmToken(), "Order Placed! 🎉",
                    "Your order #" + savedOrder.getOrderNumber() + " has been placed successfully.");
        }
        return savedOrder;
    }

    @Transactional
    public Order updateOrderStatus(Long orderId, OrderStatus newStatus) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));
        order.setStatus(newStatus);
        Order updated = orderRepository.save(order);

        // Notify customer
        if (updated.getUser().getFcmToken() != null) {
            String message = getStatusMessage(newStatus, updated.getOrderNumber());
            notificationService.sendOrderNotification(
                    updated.getUser().getFcmToken(), "Order Update 📦", message);
        }
        return updated;
    }

    public List<Order> getUserOrders(Long userId) {
        return orderRepository.findByUserIdOrderByCreatedAtDesc(userId);
    }

    public Order getOrderById(Long orderId, Long userId) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));
        if (!order.getUser().getId().equals(userId)) {
            throw new BadRequestException("Access denied");
        }
        return order;
    }

    private BigDecimal calculateDiscount(String couponCode, BigDecimal subtotal) {
        if (couponCode == null || couponCode.isBlank())
            return BigDecimal.ZERO;

        return offerRepository.findByCodeAndIsActiveTrue(couponCode)
                .map(offer -> {
                    if (offer.getMinOrderAmount() != null &&
                            subtotal.compareTo(offer.getMinOrderAmount()) < 0) {
                        return BigDecimal.ZERO;
                    }
                    BigDecimal discount = BigDecimal.ZERO;
                    if (offer.getDiscountPercent() != null) {
                        discount = subtotal.multiply(offer.getDiscountPercent())
                                .divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);
                        if (offer.getMaxDiscount() != null &&
                                discount.compareTo(offer.getMaxDiscount()) > 0) {
                            discount = offer.getMaxDiscount();
                        }
                    } else if (offer.getDiscountAmount() != null) {
                        discount = offer.getDiscountAmount();
                    }
                    offer.setUsageCount(offer.getUsageCount() + 1);
                    offerRepository.save(offer);
                    return discount;
                }).orElse(BigDecimal.ZERO);
    }

    private String generateOrderNumber() {
        return "ORD" + System.currentTimeMillis() % 1_000_000;
    }

    private String getStatusMessage(OrderStatus status, String orderNumber) {
        return switch (status) {
            case CONFIRMED -> "Order #" + orderNumber + " confirmed by restaurant!";
            case PREPARING -> "Your food is being prepared 👨‍🍳";
            case OUT_FOR_DELIVERY -> "Your order is on the way 🛵";
            case DELIVERED -> "Order delivered! Enjoy your meal 😋";
            case CANCELLED -> "Order #" + orderNumber + " has been cancelled.";
            default -> "Order status updated";
        };
    }
}
