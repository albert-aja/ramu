package com.ramu;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class RamuApplication {

    public static void main(String[] args) {
        SpringApplication.run(RamuApplication.class, args);
    }
}
