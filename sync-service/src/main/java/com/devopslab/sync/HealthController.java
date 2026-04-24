package com.devopslab.sync;

import java.util.Map;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class HealthController {

    @Value("${spring.profiles.active:qa}")
    private String activeProfile;

    @GetMapping("/health")
    public Map<String, String> health() {
        return Map.of(
            "status", "UP",
            "service", "sync-service",
            "env", activeProfile
        );
    }

    @GetMapping("/")
    public Map<String, String> root() {
        return Map.of("message", "sync-service is running");
    }
}
