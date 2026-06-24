package com.example.campusrepair.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.example.campusrepair.dto.response.Result;
import com.example.campusrepair.entity.Category;
import com.example.campusrepair.entity.User;
import com.example.campusrepair.service.AdminService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * 管理员控制器
 */
@Api(tags = "管理员接口")
@RestController
@RequestMapping("/admin")
public class AdminController {

    @Autowired
    private AdminService adminService;

    /**
     * 获取用户列表
     */
    @ApiOperation("获取用户列表")
    @GetMapping("/users")
    public Result<Page<User>> getUserList(
            @RequestParam(required = false) Integer role,
            @RequestParam(defaultValue = "1") int pageNum,
            @RequestParam(defaultValue = "10") int pageSize) {

        // 参数校验
        if (role != null && (role < 0 || role > 2)) {
            return Result.error("角色参数无效");
        }

        Page<User> page = adminService.getUserList(role, pageNum, pageSize);
        return Result.success(page);
    }

    /**
     * 获取分类列表
     */
    @ApiOperation("获取分类列表")
    @GetMapping("/categories")
    public Result<List<Category>> getCategories() {
        List<Category> categories = adminService.getAllCategories();
        return Result.success(categories);
    }

    /**
     * 获取维修员列表
     */
    @ApiOperation("获取维修员列表")
    @GetMapping("/staff")
    public Result<List<User>> getStaffList() {
        List<User> staff = adminService.getStaffList();
        return Result.success(staff);
    }

    /**
     * 获取用户统计
     */
    @ApiOperation("获取用户统计")
    @GetMapping("/user-stats")
    public Result<Map<String, Integer>> getUserStats() {
        Map<String, Integer> stats = adminService.getUserStats();
        return Result.success(stats);
    }

    /**
     * 获取分类统计
     */
    @ApiOperation("获取分类统计")
    @GetMapping("/category-stats")
    public Result<List<Map<String, Object>>> getCategoryStats() {
        List<Map<String, Object>> stats = adminService.getCategoryStats();
        return Result.success(stats);
    }

    /**
     * 获取位置统计
     */
    @ApiOperation("获取位置统计")
    @GetMapping("/location-stats")
    public Result<List<Map<String, Object>>> getLocationStats() {
        List<Map<String, Object>> stats = adminService.getLocationStats();
        return Result.success(stats);
    }

    /**
     * 新增分类
     */
    @ApiOperation("新增分类")
    @PostMapping("/category/add")
    public Result<String> addCategory(@RequestBody Category category) {
        if (category.getName() == null || category.getName().trim().isEmpty()) {
            return Result.error("分类名称不能为空");
        }
        adminService.addCategory(category.getName().trim());
        return Result.success("添加成功", null);
    }

    /**
     * 删除分类
     */
    @ApiOperation("删除分类")
    @DeleteMapping("/category/{id}")
    public Result<String> deleteCategory(@PathVariable Long id) {
        adminService.deleteCategory(id);
        return Result.success("删除成功", null);
    }

    /**
     * 获取所有工单列表(管理员)
     */
    @ApiOperation("获取所有工单列表")
    @GetMapping("/orders")
    public Result<Page<Map<String, Object>>> getAllOrders(
            @RequestParam(required = false) Integer status,
            @RequestParam(required = false) Long categoryId,
            @RequestParam(defaultValue = "1") int pageNum,
            @RequestParam(defaultValue = "10") int pageSize) {
        Page<Map<String, Object>> page = adminService.getAllOrders(status, categoryId, pageNum, pageSize);
        return Result.success(page);
    }

    /**
     * 分配维修员
     */
    @ApiOperation("分配维修员")
    @PutMapping("/order/{orderId}/assign")
    public Result<String> assignOrder(
            @PathVariable Long orderId,
            @RequestBody Map<String, Long> params) {
        Long staffId = params.get("staffId");
        if (staffId == null) {
            return Result.error("请选择维修员");
        }
        adminService.assignOrder(orderId, staffId);
        return Result.success("分配成功", null);
    }

    /**
     * 更新工单状态(管理员)
     */
    @ApiOperation("更新工单状态")
    @PutMapping("/order/{orderId}/status")
    public Result<String> updateOrderStatus(
            @PathVariable Long orderId,
            @RequestBody Map<String, Integer> params) {
        Integer status = params.get("status");
        if (status == null || status < 0 || status > 5) {
            return Result.error("状态参数无效");
        }
        adminService.updateOrderStatus(orderId, status);
        return Result.success("更新成功", null);
    }

    /**
     * 获取工单统计(管理员)
     */
    @ApiOperation("获取工单统计")
    @GetMapping("/order-stats")
    public Result<Map<String, Integer>> getOrderStats() {
        Map<String, Integer> stats = adminService.getOrderStats();
        return Result.success(stats);
    }
}