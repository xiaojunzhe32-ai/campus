package com.example.campusrepair.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.example.campusrepair.entity.Category;
import com.example.campusrepair.entity.RepairOrder;
import com.example.campusrepair.entity.User;
import com.example.campusrepair.enums.OrderStatus;
import com.example.campusrepair.enums.UserRole;
import com.example.campusrepair.mapper.CategoryMapper;
import com.example.campusrepair.mapper.RepairOrderMapper;
import com.example.campusrepair.mapper.UserMapper;
import com.example.campusrepair.exception.BusinessException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

/**
 * 管理员服务
 */
@Service
public class AdminService {

    private static final Logger log = LoggerFactory.getLogger(AdminService.class);

    @Autowired
    private UserMapper userMapper;

    @Autowired
    private CategoryMapper categoryMapper;

    @Autowired
    private RepairOrderMapper orderMapper;

    /**
     * 获取用户列表(分页)
     */
    public Page<User> getUserList(Integer role, int pageNum, int pageSize) {
        log.debug("获取用户列表: role={}, pageNum={}, pageSize={}", role, pageNum, pageSize);
        Page<User> page = new Page<>(pageNum, pageSize);
        LambdaQueryWrapper<User> wrapper = new LambdaQueryWrapper<>();
        if (role != null) {
            wrapper.eq(User::getRole, role);
        }
        wrapper.eq(User::getStatus, 1);
        return userMapper.selectPage(page, wrapper);
    }

    /**
     * 获取所有分类
     */
    public List<Category> getAllCategories() {
        LambdaQueryWrapper<Category> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Category::getStatus, 1);
        wrapper.orderByAsc(Category::getSortOrder);
        return categoryMapper.selectList(wrapper);
    }

    /**
     * 获取各分类工单统计
     */
    public List<Map<String, Object>> getCategoryStats() {
        return orderMapper.countByCategory();
    }

    /**
     * 获取各位置工单统计
     */
    public List<Map<String, Object>> getLocationStats() {
        return orderMapper.countByLocation();
    }

    /**
     * 获取维修员列表
     */
    public List<User> getStaffList() {
        return userMapper.findByRole(UserRole.STAFF.getCode());
    }

    /**
     * 统计各角色用户数量
     */
    public Map<String, Integer> getUserStats() {
        Map<String, Integer> stats = new java.util.HashMap<>();
        stats.put("studentCount", userMapper.countByRole(UserRole.STUDENT.getCode()));
        stats.put("staffCount", userMapper.countByRole(UserRole.STAFF.getCode()));
        stats.put("adminCount", userMapper.countByRole(UserRole.ADMIN.getCode()));
        return stats;
    }

    /**
     * 新增分类
     */
    public void addCategory(String name) {
        Category category = new Category();
        category.setName(name);
        category.setStatus(1);
        category.setSortOrder(0);
        categoryMapper.insert(category);
    }

    /**
     * 删除分类（软删除）
     */
    public void deleteCategory(Long id) {
        Category category = categoryMapper.selectById(id);
        if (category != null) {
            category.setStatus(0);
            categoryMapper.updateById(category);
        }
    }

    /**
     * 获取所有工单列表(管理员)
     */
    public Page<Map<String, Object>> getAllOrders(Integer status, Long categoryId, int pageNum, int pageSize) {
        log.debug("获取所有工单: status={}, categoryId={}, pageNum={}, pageSize={}", status, categoryId, pageNum, pageSize);
        Page<Map<String, Object>> page = new Page<>(pageNum, pageSize);

        // 处理-1的情况：-1表示查询全部，应该传null给Mapper
        Integer queryStatus = (status != null && status >= 0) ? status : null;
        Long queryCategoryId = (categoryId != null && categoryId >= 0) ? categoryId : null;

        log.debug("实际查询参数: queryStatus={}, queryCategoryId={}", queryStatus, queryCategoryId);
        return orderMapper.findAllOrders(page, queryStatus, queryCategoryId);
    }

    /**
     * 分配维修员
     */
    @Transactional
    public void assignOrder(Long orderId, Long staffId) {
        RepairOrder order = orderMapper.selectById(orderId);
        if (order == null) {
            throw new BusinessException("工单不存在");
        }
        log.debug("分配工单: orderId={}, orderStatus={}, expectedStatus={}", orderId, order.getStatus(), OrderStatus.PENDING.getCode());

        if (order.getStatus() != OrderStatus.PENDING.getCode()) {
            throw new BusinessException("只有待处理状态的工单可分配，当前状态: " + order.getStatus());
        }

        // 验证维修员
        User staff = userMapper.selectById(staffId);
        if (staff == null) {
            throw new BusinessException("维修员不存在");
        }
        log.debug("维修员信息: staffId={}, role={}, expectedRole={}", staffId, staff.getRole(), UserRole.STAFF.getCode());
        if (staff.getRole() != UserRole.STAFF.getCode()) {
            throw new BusinessException("该用户不是维修员，角色: " + staff.getRole());
        }

        order.setAssigneeId(staffId);
        order.setStatus(OrderStatus.ACCEPTED.getCode());
        order.setAssignTime(LocalDateTime.now());
        orderMapper.updateById(order);
        log.info("工单已分配: orderId={}, staffId={}", orderId, staffId);
    }

    /**
     * 更新工单状态(管理员)
     */
    @Transactional
    public void updateOrderStatus(Long orderId, Integer status) {
        RepairOrder order = orderMapper.selectById(orderId);
        if (order == null) {
            throw new BusinessException("工单不存在");
        }
        order.setStatus(status);
        if (status == OrderStatus.COMPLETED.getCode()) {
            order.setCompleteTime(LocalDateTime.now());
        }
        orderMapper.updateById(order);
        log.info("工单状态已更新: orderId={}, status={}", orderId, status);
    }

    /**
     * 获取工单统计(管理员)
     */
    public Map<String, Integer> getOrderStats() {
        Map<String, Integer> stats = orderMapper.countAllByStatus();
        if (stats == null) {
            stats = new java.util.HashMap<>();
            stats.put("total", 0);
            stats.put("pending", 0);
            stats.put("processing", 0);
            stats.put("completed", 0);
        }
        return stats;
    }
}