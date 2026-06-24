package com.example.campusrepair.controller;

import com.example.campusrepair.dto.response.LoginResponse;
import com.example.campusrepair.dto.response.Result;
import com.example.campusrepair.entity.User;
import com.example.campusrepair.service.AuthService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 认证控制器 - 登录/注册
 */
@Api(tags = "认证接口")
@RestController
@RequestMapping("/auth")
public class AuthController {

    @Autowired
    private AuthService authService;

    /**
     * 用户登录
     */
    @ApiOperation("用户登录")
    @PostMapping("/login")
    public Result<LoginResponse> login(@RequestBody Map<String, String> params) {
        String username = params.get("username");
        String password = params.get("password");

        LoginResponse response = authService.login(username, password);
        return Result.success("登录成功", response);
    }

    /**
     * 用户注册
     */
    @ApiOperation("用户注册")
    @PostMapping("/register")
    public Result<User> register(@RequestBody Map<String, Object> params) {
        String username = (String) params.get("username");
        String password = (String) params.get("password");
        String realName = (String) params.get("realName");
        String phone = (String) params.get("phone");
        Integer role = params.get("role") != null ? (Integer) params.get("role") : 0;
        String dormitory = (String) params.get("dormitory");
        String roomNumber = (String) params.get("roomNumber");

        User user = authService.register(username, password, realName, phone, role, dormitory, roomNumber);
        return Result.success("注册成功", user);
    }

    /**
     * 获取当前用户信息
     */
    @ApiOperation("获取当前用户信息")
    @GetMapping("/info")
    public Result<User> getUserInfo(@RequestAttribute("userId") Long userId) {
        User user = authService.getUserById(userId);
        return Result.success(user);
    }
}