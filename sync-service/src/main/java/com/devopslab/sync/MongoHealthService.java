package com.devopslab.sync;

import java.util.Map;

import org.bson.Document;
import org.springframework.stereotype.Service;

import com.mongodb.client.MongoClient;

@Service
public class MongoHealthService {

    private final MongoClient mongoClient;

    public MongoHealthService(MongoClient mongoClient) {
        this.mongoClient = mongoClient;
    }

    public Map<String, String> check() {
        try {
            mongoClient.getDatabase("admin").runCommand(new Document("ping", 1));
            return Map.of("status", "UP", "details", "MongoDB ping succeeded");
        } catch (Exception ex) {
            return Map.of("status", "DOWN", "details", ex.getMessage());
        }
    }
}
