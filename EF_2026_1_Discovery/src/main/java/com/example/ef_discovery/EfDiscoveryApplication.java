package com.example.ef_discovery;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.netflix.eureka.server.EnableEurekaServer;

@SpringBootApplication
@EnableEurekaServer
public class EfDiscoveryApplication {

    public static void main(String[] args) {
        SpringApplication.run(EfDiscoveryApplication.class, args);
    }

}
