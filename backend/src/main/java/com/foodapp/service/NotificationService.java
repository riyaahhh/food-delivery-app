package com.foodapp.service;

import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.Notification;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

@Slf4j
@Service
public class NotificationService {

    @Async
    public void sendOrderNotification(String fcmToken, String title, String body) {
        try {
            Message message = Message.builder()
                    .setToken(fcmToken)
                    .setNotification(Notification.builder()
                            .setTitle(title)
                            .setBody(body)
                            .build())
                    .build();
            String response = FirebaseMessaging.getInstance().send(message);
            log.info("FCM notification sent: {}", response);
        } catch (Exception e) {
            log.error("Error sending FCM notification: {}", e.getMessage());
        }
    }

    @Async
    public void sendDataMessage(String fcmToken, String title, String body,
            java.util.Map<String, String> data) {
        try {
            Message.Builder builder = Message.builder()
                    .setToken(fcmToken)
                    .setNotification(Notification.builder()
                            .setTitle(title)
                            .setBody(body)
                            .build());
            if (data != null) {
                data.forEach(builder::putData);
            }
            FirebaseMessaging.getInstance().send(builder.build());
        } catch (Exception e) {
            log.error("Error sending FCM data message: {}", e.getMessage());
        }
    }
}
