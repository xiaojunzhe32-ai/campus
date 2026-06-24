package com.example.campusrepair.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import springfox.documentation.builders.ApiInfoBuilder;
import springfox.documentation.builders.PathSelectors;
import springfox.documentation.builders.RequestHandlerSelectors;
import springfox.documentation.oas.annotations.EnableOpenApi;
import springfox.documentation.service.ApiInfo;
import springfox.documentation.spi.DocumentationType;
import springfox.documentation.spring.web.plugins.Docket;

/**
 * Swagger API文档配置
 * 解决Spring Boot 2.6+与Swagger 3.0.0兼容性问题
 */
@Configuration
@EnableOpenApi
public class SwaggerConfig {

    @Value("${spring.mvc.servlet.path:/}")
    private String servletPath;

    @Bean
    public Docket createRestApi() {
        return new Docket(DocumentationType.OAS_30)
                .apiInfo(apiInfo())
                .select()
                .apis(RequestHandlerSelectors.basePackage("com.example.campusrepair.controller"))
                .paths(PathSelectors.any())
                .build()
                .pathMapping(servletPath);
    }

    private ApiInfo apiInfo() {
        return new ApiInfoBuilder()
                .title("校园报修系统API文档")
                .description("校园报修系统后端接口文档")
                .version("1.0.0")
                .build();
    }
}