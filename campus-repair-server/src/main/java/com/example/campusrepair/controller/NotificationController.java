package com.example.campusrepair.controller;

import com.example.campusrepair.dto.response.Result;
import com.example.campusrepair.entity.Notification;
import com.example.campusrepair.exception.BusinessException;
import com.example.campusrepair.mapper.NotificationMapper;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 通知消息控制器
 */
@Api(tags = "通知消息接口")
@RestController
@RequestMapping("/notification")
public class NotificationController {

    private static final Logger log = LoggerFactory.getLogger(NotificationController.class);

    @Autowired
    private NotificationMapper notificationMapper;

    /**
     * 获取我的通知列表
     */
    @ApiOperation("获取我的通知列表")
    @GetMapping("/my-list")
    public Result<List<Notification>> getMyNotifications(@RequestAttribute("userId") Long userId) {
        List<Notification> notifications = notificationMapper.findByUserId(userId);
        return Result.success(notifications);
    }

    /**
     * 获取未读通知数量
     */
    @ApiOperation("获取未读通知数量")
    @GetMapping("/unread-count")
    public Result<Map<String, Integer>> getUnreadCount(@RequestAttribute("userId") Long userId) {
        Integer count = notificationMapper.countUnread(userId);
        Map<String, Integer> result = new HashMap<>();
        result.put("count", count != null ? count : 0);
        return Result.success(result);
    }

    /**
     * 标记通知为已读 - 增加权限校验
     */
    @ApiOperation("标记通知为已读")
    @PutMapping("/read/{id}")
    public Result<String> markAsRead(
            @PathVariable Long id,
            @RequestAttribute("userId") Long userId) {

        // 权限校验：只能标记自己的通知
        Integer ownership = notificationMapper.checkOwnership(id, userId);
        if (ownership == null || ownership == 0) {
            throw new BusinessException("无权操作此通知");
        }

        notificationMapper.markAsRead(id);
        log.debug("通知已标记为已读: id={}, userId={}", id, userId);
        return Result.success("标记成功");
    }

    /**
     * 标记所有通知为已读 - 使用批量更新
     */
    @ApiOperation("标记所有通知为已读")
    @PutMapping("/read-all")
    public Result<String> markAllAsRead(@RequestAttribute("userId") Long userId) {
        notificationMapper.markAllAsReadByUserId(userId);
        log.debug("所有通知已标记为已读: userId={}", userId);
        return Result.success("全部标记成功");
    }
}