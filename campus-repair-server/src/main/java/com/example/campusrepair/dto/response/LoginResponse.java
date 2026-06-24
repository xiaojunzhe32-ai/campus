package com.example.campusrepair.dto.response;

import lombok.Data;

/**
 * 登录响应DTO
 */
@Data
public class LoginResponse {
    private String token;
    private UserInfo userInfo;

    @Data
    public static class UserInfo {
        private Long id;
        private String username;
        private String realName;
        private String phone;
        private Integer role;
        private String avatarUrl;
        private String dormitory;
        private String roomNumber;
    }
}