package com.example.campusrepair.config;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.example.campusrepair.entity.User;
import com.example.campusrepair.mapper.UserMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.util.List;

/**
 * 数据初始化配置 - 启动时检查并修复用户密码hash
 */
@Component
public class DataInitConfig implements CommandLineRunner {

    @Autowired
    private UserMapper userMapper;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Override
    public void run(String... args) throws Exception {
        // 检查测试用户密码，如果hash不正确则更新
        initTestUsers();
    }

    private void initTestUsers() {
        try {
            // 获取所有测试用户
            LambdaQueryWrapper<User> wrapper = new LambdaQueryWrapper<>();
            wrapper.in(User::getUsername, "admin", "worker001", "worker002", "student001", "student002", "student003");
            List<User> users = userMapper.selectList(wrapper);

            // 正确的密码hash (123456)
            String correctHash = passwordEncoder.encode("123456");

            for (User user : users) {
                // 如果密码验证失败，说明hash不正确，需要更新
                if (!passwordEncoder.matches("123456", user.getPassword())) {
                    user.setPassword(correctHash);
                    userMapper.updateById(user);
                    System.out.println("已更新用户 " + user.getUsername() + " 的密码hash");
                }
            }

            System.out.println("用户密码初始化完成");
        } catch (Exception e) {
            System.out.println("用户密码检查跳过: " + e.getMessage());
        }
    }
}