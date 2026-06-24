package com.example.campusrepair.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.example.campusrepair.dto.response.Result;
import com.example.campusrepair.entity.RepairOrder;
import com.example.campusrepair.exception.BusinessException;
import com.example.campusrepair.service.OrderService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 报修工单控制器 - 学生端
 */
@Api(tags = "报修工单接口")
@RestController
@RequestMapping("/order")
public class OrderController {

    private static final Logger log = LoggerFactory.getLogger(OrderController.class);

    @Autowired
    private OrderService orderService;

    /**
     * 创建报修工单
     */
    @ApiOperation("创建报修工单")
    @PostMapping("/create")
    public Result<RepairOrder> createOrder(
            @RequestAttribute("userId") Long userId,
            @RequestBody Map<String, Object> params) {

        // 参数校验
        if (params.get("categoryId") == null) {
            throw new BusinessException("请选择报修类型");
        }
        if (params.get("dormitory") == null || params.get("dormitory").toString().trim().isEmpty()) {
            throw new BusinessException("请输入宿舍楼");
        }
        if (params.get("roomNumber") == null || params.get("roomNumber").toString().trim().isEmpty()) {
            throw new BusinessException("请输入房间号");
        }
        if (params.get("contactPhone") == null || params.get("contactPhone").toString().trim().isEmpty()) {
            throw new BusinessException("请输入联系电话");
        }
        if (params.get("title") == null || params.get("title").toString().trim().isEmpty()) {
            throw new BusinessException("请输入报修标题");
        }

        Long categoryId = Long.valueOf(params.get("categoryId").toString());
        String dormitory = (String) params.get("dormitory");
        String roomNumber = (String) params.get("roomNumber");
        String contactPhone = (String) params.get("contactPhone");
        String title = (String) params.get("title");
        String description = params.get("description") != null ? (String) params.get("description") : "";
        Integer priority = params.get("priority") != null ? (Integer) params.get("priority") : 1;
        String images = params.get("images") != null ? (String) params.get("images") : null;

        log.debug("创建报修: userId={}, categoryId={}, title={}", userId, categoryId, title);
        RepairOrder order = orderService.createOrder(userId, categoryId, dormitory, roomNumber,
                contactPhone, title, description, priority, images);
        return Result.success("报修提交成功", order);
    }

    /**
     * 获取我的报修列表
     */
    @ApiOperation("获取我的报修列表")
    @GetMapping("/my-list")
    public Result<IPage<RepairOrder>> getMyOrders(
            @RequestAttribute("userId") Long userId,
            @RequestParam(required = false) Integer status,
            @RequestParam(defaultValue = "1") int pageNum,
            @RequestParam(defaultValue = "10") int pageSize) {

        IPage<RepairOrder> page = orderService.getUserOrders(userId, status, pageNum, pageSize);
        return Result.success(page);
    }

    /**
     * 获取工单详情 - 增加权限校验
     */
    @ApiOperation("获取工单详情")
    @GetMapping("/detail/{orderId}")
    public Result<Map<String, Object>> getOrderDetail(
            @PathVariable Long orderId,
            @RequestAttribute("userId") Long userId) {

        Map<String, Object> detail = orderService.getOrderDetail(orderId, userId);
        return Result.success(detail);
    }

    /**
     * 取消工单
     */
    @ApiOperation("取消工单")
    @PutMapping("/cancel/{orderId}")
    public Result<String> cancelOrder(
            @PathVariable Long orderId,
            @RequestAttribute("userId") Long userId) {

        orderService.cancelOrder(orderId, userId);
        return Result.success("取消成功");
    }

    /**
     * 删除工单
     */
    @ApiOperation("删除工单")
    @DeleteMapping("/{orderId}")
    public Result<String> deleteOrder(
            @PathVariable Long orderId,
            @RequestAttribute("userId") Long userId) {

        orderService.deleteOrder(orderId, userId);
        return Result.success("删除成功");
    }

    /**
     * 评价工单
     */
    @ApiOperation("评价工单")
    @PostMapping("/evaluate/{orderId}")
    public Result<String> evaluateOrder(
            @PathVariable Long orderId,
            @RequestAttribute("userId") Long userId,
            @RequestBody Map<String, Object> params) {

        // 参数校验
        if (params.get("rating") == null) {
            throw new BusinessException("请提供评分");
        }

        Integer rating = (Integer) params.get("rating");
        String feedback = params.get("feedback") != null ? (String) params.get("feedback") : "";

        if (rating < 1 || rating > 5) {
            throw new BusinessException("评分必须在1-5之间");
        }

        orderService.evaluateOrder(orderId, userId, rating, feedback);
        return Result.success("评价成功");
    }

    /**
     * 获取我的工单统计
     */
    @ApiOperation("获取我的工单统计")
    @GetMapping("/my-stats")
    public Result<Map<String, Integer>> getMyStats(@RequestAttribute("userId") Long userId) {
        Map<String, Integer> stats = orderService.getUserOrderStats(userId);
        return Result.success(stats);
    }
}