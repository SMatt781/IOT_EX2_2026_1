package com.example.fc_gateway;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;

@SpringBootApplication
@EnableDiscoveryClient
public class FcGatewayApplication {

    public static void main(String[] args) {
        SpringApplication.run(FcGatewayApplication.class, args);
    }

}
