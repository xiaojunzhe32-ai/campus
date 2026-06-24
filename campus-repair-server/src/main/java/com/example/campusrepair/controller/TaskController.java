package com.example.campusrepair.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.example.campusrepair.dto.response.Result;
import com.example.campusrepair.entity.RepairOrder;
import com.example.campusrepair.exception.BusinessException;
import com.example.campusrepair.service.TaskService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 维修任务控制器 - 维修工端
 */
@Api(tags = "维修任务接口")
@RestController
@RequestMapping("/task")
public class TaskController {

    private static final Logger log = LoggerFactory.getLogger(TaskController.class);

    @Autowired
    private TaskService taskService;

    /**
     * 获取我的任务列表
     */
    @ApiOperation("获取我的任务列表")
    @GetMapping("/my")
    public Result<IPage<RepairOrder>> getMyTasks(
            @RequestAttribute("userId") Long userId,
            @RequestParam(required = false) Integer status,
            @RequestParam(defaultValue = "1") int pageNum,
            @RequestParam(defaultValue = "10") int pageSize) {

        IPage<RepairOrder> page = taskService.getStaffTasks(userId, status, pageNum, pageSize);
        return Result.success(page);
    }

    /**
     * 接单
     */
    @ApiOperation("接单")
    @PostMapping("/accept/{orderId}")
    public Result<RepairOrder> acceptTask(
            @PathVariable Long orderId,
            @RequestAttribute("userId") Long userId) {

        log.debug("维修员接单: orderId={}, userId={}", orderId, userId);
        RepairOrder order = taskService.acceptTask(orderId, userId);
        return Result.success("接单成功", order);
    }

    /**
     * 开始处理
     */
    @ApiOperation("开始处理")
    @PostMapping("/start/{orderId}")
    public Result<RepairOrder> startTask(
            @PathVariable Long orderId,
            @RequestAttribute("userId") Long userId) {

        log.debug("开始维修: orderId={}, userId={}", orderId, userId);
        RepairOrder order = taskService.startTask(orderId, userId);
        return Result.success("开始处理", order);
    }

    /**
     * 完成任务
     */
    @ApiOperation("完成任务")
    @PostMapping("/complete/{orderId}")
    public Result<RepairOrder> completeTask(
            @PathVariable Long orderId,
            @RequestAttribute("userId") Long userId,
            @RequestBody Map<String, Object> params) {

        // 参数校验
        if (params.get("repairResult") == null || params.get("repairResult").toString().trim().isEmpty()) {
            throw new BusinessException("请填写维修结果");
        }

        String repairResult = params.get("repairResult").toString();
        log.debug("完成维修: orderId={}, userId={}", orderId, userId);
        RepairOrder order = taskService.completeTask(orderId, userId, repairResult);
        return Result.success("已完成", order);
    }

    /**
     * 获取我的任务统计
     */
    @ApiOperation("获取我的任务统计")
    @GetMapping("/my-stats")
    public Result<Map<String, Integer>> getMyStats(@RequestAttribute("userId") Long userId) {
        Map<String, Integer> stats = taskService.getStaffTaskStats(userId);
        return Result.success(stats);
    }
}