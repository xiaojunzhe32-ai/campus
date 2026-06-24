package com.example.campusrepair;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * 校园报修系统启动类
 * JDK 1.8 + Spring Boot 2.7.18 + MyBatis-Plus
 */
@SpringBootApplication
@MapperScan("com.example.campusrepair.mapper")
public class CampusRepairApplication {

    public static void main(String[] args) {
        SpringApplication.run(CampusRepairApplication.class, args);
        System.out.println("========================================");
        System.out.println("  校园报修系统启动成功！");
        System.out.println("  API文档: http://localhost:8080/swagger-ui/");
        System.out.println("========================================");
    }
}