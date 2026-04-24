package com.devopslab.sync;

import java.util.Map;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class HealthController {

    private final AppProperties appProperties;
    private final MongoHealthService mongoHealthService;

    public HealthController(AppProperties appProperties, MongoHealthService mongoHealthService) {
        this.appProperties = appProperties;
        this.mongoHealthService = mongoHealthService;
    }

    @GetMapping("/health")
    public Map<String, String> health() {
        return Map.of(
            "status", "UP",
            "service", "sync-service",
            "env", appProperties.getEnvironment()
        );
    }

    @GetMapping("/health/db")
    public Map<String, String> dbHealth() {
        return mongoHealthService.check();
    }

    @GetMapping("/")
    public Map<String, String> root() {
        return Map.of("message", "sync-service is running");
    }
}
